import os
import json
import httpx
import faiss
import numpy as np
from typing import Dict, Any, List, Optional
from sentence_transformers import SentenceTransformer
from jinja2 import Template

# --- Configuration ---
OLLAMA_BASE_URL = "http://localhost:11434"
DEFAULT_LLM_MODEL = "llama3"
PROMPT_DIR = "app/prompts"
VECTOR_STORE_DIR = "data/vector_store"
EMBEDDING_MODEL = 'all-MiniLM-L6-v2'

os.makedirs(VECTOR_STORE_DIR, exist_ok=True)


class PromptManager:
    """Manages loading and versioning of prompts."""

    def get_prompt(self, persona: str, version: str = "v1") -> Optional[Template]:
        """
        Loads a prompt template from the filesystem.

        Args:
            persona: The AI persona (e.g., 'ai_trainer', 'memory_summarizer').
            version: The version of the prompt to load.

        Returns:
            A Jinja2 Template object or None if not found.
        """
        prompt_path = os.path.join(PROMPT_DIR, version, f"{persona}.txt")
        if not os.path.exists(prompt_path):
            return None
        with open(prompt_path, "r", encoding="utf-8") as f:
            return Template(f.read())


class VectorMemoryService:
    """
    Manages per-user vector memory using FAISS and sentence-transformers.
    Each user has their own index and metadata file.
    """

    def __init__(self):
        self.model = SentenceTransformer(EMBEDDING_MODEL)
        self.dimension = self.model.get_sentence_embedding_dimension()

    def _get_user_paths(self, user_id: int) -> (str, str):
        """Returns the paths for a user's FAISS index and metadata."""
        base_path = os.path.join(VECTOR_STORE_DIR, f"user_{user_id}")
        return f"{base_path}.faiss", f"{base_path}_meta.json"

    def add_memory(self, user_id: int, text: str):
        """Adds a new piece of text to the user's memory."""
        index_path, meta_path = self._get_user_paths(user_id)

        # Load or create index
        if os.path.exists(index_path):
            index = faiss.read_index(index_path)
            with open(meta_path, "r") as f:
                metadata = json.load(f)
        else:
            index = faiss.IndexFlatL2(self.dimension)
            metadata = []

        # Add new memory
        embedding = self.model.encode([text], convert_to_tensor=False)
        index.add(embedding.astype('float32'))
        metadata.append(text)

        # Save back to disk
        faiss.write_index(index, index_path)
        with open(meta_path, "w") as f:
            json.dump(metadata, f)

    def search_memories(self, user_id: int, query_text: str, k: int = 5) -> List[str]:
        """Searches for relevant memories for a user."""
        index_path, meta_path = self._get_user_paths(user_id)

        if not os.path.exists(index_path):
            return []

        index = faiss.read_index(index_path)
        if index.ntotal == 0:
            return []
            
        with open(meta_path, "r") as f:
            metadata = json.load(f)

        query_embedding = self.model.encode([query_text], convert_to_tensor=False)
        
        # Ensure k is not greater than the number of items in the index
        k = min(k, index.ntotal)

        distances, indices = index.search(query_embedding.astype('float32'), k)

        # Retrieve the original text for the found indices
        relevant_memories = [metadata[i] for i in indices[0]]
        return relevant_memories


class AIManager:
    """
    The main AI orchestration service.
    Connects prompts, memory, and the LLM.
    """

    def __init__(self):
        self.prompt_manager = PromptManager()
        self.memory_service = VectorMemoryService()
        self.client = httpx.AsyncClient(base_url=OLLAMA_BASE_URL, timeout=120.0)

    async def _call_ollama(self, prompt: str, format: str = "") -> Dict[str, Any]:
        """
        Makes an asynchronous call to the Ollama API.

        Args:
            prompt: The full prompt to send to the model.
            format: The requested response format (e.g., "json").

        Returns:
            The parsed JSON response from Ollama.
        """
        payload = {
            "model": DEFAULT_LLM_MODEL,
            "prompt": prompt,
            "stream": False,
            "options": {
                "temperature": 0.5,
            }
        }
        if format:
            payload["format"] = format

        try:
            response = await self.client.post("/api/generate", json=payload)
            response.raise_for_status()
            return response.json()
        except httpx.RequestError as e:
            print(f"Error calling Ollama: {e}")
            raise ConnectionError("Could not connect to the local AI service.") from e

    async def _summarize_and_store_memory(self, user_id: int, conversation_text: str):
        """
        Uses a dedicated prompt to summarize a conversation and store it in vector memory.
        """
        summarizer_template = self.prompt_manager.get_prompt("memory_summarizer")
        if not summarizer_template:
            print("Warning: memory_summarizer prompt not found. Skipping memory storage.")
            return

        prompt = summarizer_template.render(conversation=conversation_text)
        
        try:
            response_data = await self._call_ollama(prompt)
            summary = response_data.get("response", "").strip()

            if summary:
                self.memory_service.add_memory(user_id, summary)
                print(f"Stored new memory for user {user_id}: '{summary}'")
        except Exception as e:
            print(f"Error during memory summarization: {e}")

    async def get_chat_response(self, user_id: int, user_message: str, persona: str) -> str:
        """
        Generates a conversational response from an AI persona.

        This method retrieves context from memory, constructs a prompt, gets a
        response from the LLM, and then summarizes the interaction to create a new memory.
        """
        # 1. Retrieve relevant memories
        memories = self.memory_service.search_memories(user_id, user_message)
        memory_context = "\n".join(f"- {mem}" for mem in memories) if memories else "No past context available."

        # 2. Get the persona prompt
        template = self.prompt_manager.get_prompt(persona)
        if not template:
            return "Error: The requested AI persona is not configured."

        # 3. Construct the final prompt
        final_prompt = template.render(
            memory_context=memory_context,
            user_request=user_message
        )

        # 4. Call the LLM
        try:
            response_data = await self._call_ollama(final_prompt)
            ai_response = response_data.get("response", "I am unable to respond at the moment.").strip()
        except ConnectionError as e:
            return str(e)

        # 5. Asynchronously summarize and store the new memory
        # This is a "fire-and-forget" task in the background
        conversation_to_summarize = f"User: {user_message}\nAI: {ai_response}"
        # In a real production app, you'd use a background task runner like Celery or FastAPI's BackgroundTasks
        import asyncio
        asyncio.create_task(self._summarize_and_store_memory(user_id, conversation_to_summarize))

        return ai_response

    async def generate_structured_output(self, user_id: int, user_request: Dict[str, Any], persona: str) -> Dict[str, Any]:
        """
        Generates a structured JSON output from an AI persona.
        """
        # 1. Retrieve relevant memories
        # We can serialize the user request to find relevant memories
        query_text = json.dumps(user_request)
        memories = self.memory_service.search_memories(user_id, query_text)
        memory_context = "\n".join(f"- {mem}" for mem in memories) if memories else "No past context available."

        # 2. Get the persona prompt
        template = self.prompt_manager.get_prompt(persona)
        if not template:
            raise ValueError(f"Persona '{persona}' not found.")

        # 3. Construct the final prompt
        final_prompt = template.render(
            memory_context=memory_context,
            user_request=json.dumps(user_request, indent=2)
        )

        # 4. Call the LLM, requesting JSON format
        try:
            response_data = await self._call_ollama(final_prompt, format="json")
            # The response from Ollama with format='json' is a string that needs to be parsed
            json_string = response_data.get("response", "{}")
            structured_response = json.loads(json_string)
            
            # 5. Summarize and store memory
            conversation_to_summarize = f"User requested a plan with these details: {query_text}\nAI generated a plan named: {structured_response.get('program_name', 'N/A')}"
            import asyncio
            asyncio.create_task(self._summarize_and_store_memory(user_id, conversation_to_summarize))

            return structured_response

        except (ConnectionError, json.JSONDecodeError, httpx.HTTPStatusError) as e:
            print(f"Error generating structured output: {e}")
            # In a real app, you'd have more specific error handling and Pydantic validation
            raise RuntimeError("Failed to generate a valid structured response from the AI.") from e


# --- Example Usage (for testing) ---
async def main():
    ai_manager = AIManager()
    user_id = 101 # Example user

    # Test chat
    print("--- Testing Chat ---")
    response = await ai_manager.get_chat_response(user_id, "I want to start working out but I only have dumbbells.", "ai_trainer")
    print(f"AI Trainer Response: {response}")

    # Test structured generation
    print("\n--- Testing Structured Generation ---")
    request = {"goal": "build muscle", "experience": "beginner", "days_per_week": 3, "equipment": ["dumbbells", "bodyweight"]}
    plan = await ai_manager.generate_structured_output(user_id, request, "ai_trainer")
    print(f"Generated Plan: {json.dumps(plan, indent=2)}")

if __name__ == "__main__":
    import asyncio
    # This allows running the async main function from a script
    asyncio.run(main())