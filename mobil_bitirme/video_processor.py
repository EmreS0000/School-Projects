import cv2
import mediapipe as mp
import numpy as np
import ffmpeg
import os
import uuid
from typing import Dict, Any, Optional, List, Tuple

# --- Constants ---
OUTPUT_DIR = "data/generated_media"
os.makedirs(OUTPUT_DIR, exist_ok=True)

class VideoProcessorService:
    """
    A service to process user-uploaded workout videos.
    It extracts pose landmarks, segments a single repetition, and generates a GIF.
    """

    def __init__(self):
        """Initializes the MediaPipe Pose model."""
        self.mp_pose = mp.solutions.pose
        # Initialize Pose with higher complexity for better accuracy, but still CPU-friendly.
        self.pose = self.mp_pose.Pose(
            static_image_mode=False,
            model_complexity=1,
            enable_segmentation=False,
            min_detection_confidence=0.5,
            min_tracking_confidence=0.5
        )
        self.mp_drawing = mp.solutions.drawing_utils

    def __del__(self):
        """Cleans up the MediaPipe Pose instance."""
        self.pose.close()

    def _get_video_properties(self, video_path: str) -> Tuple[cv2.VideoCapture, float, int, int]:
        """Opens a video file and returns its properties."""
        cap = cv2.VideoCapture(video_path)
        if not cap.isOpened():
            raise IOError(f"Cannot open video file: {video_path}")
        
        fps = cap.get(cv2.CAP_PROP_FPS)
        width = int(cap.get(cv2.CAP_PROP_FRAME_WIDTH))
        height = int(cap.get(cv2.CAP_PROP_FRAME_HEIGHT))
        
        return cap, fps, width, height

    def _extract_landmarks(self, video_path: str) -> Tuple[List[Any], float]:
        """
        Extracts pose landmarks from each frame of a video.

        Args:
            video_path: The path to the input video file.

        Returns:
            A tuple containing:
            - A list of landmark results from MediaPipe for each frame.
            - The frames per second (fps) of the video.
        """
        cap, fps, _, _ = self._get_video_properties(video_path)
        
        all_landmarks = []
        try:
            while cap.isOpened():
                ret, frame = cap.read()
                if not ret:
                    break

                # Convert the BGR image to RGB
                image = cv2.cvtColor(frame, cv2.COLOR_BGR2RGB)
                image.flags.writeable = False

                # Process the image and get pose landmarks
                results = self.pose.process(image)
                
                all_landmarks.append(results.pose_landmarks)
        finally:
            cap.release()
            
        return all_landmarks, fps

    def _segment_repetition_by_hip_movement(self, landmarks: List[Any], fps: float) -> Optional[Tuple[int, int]]:
        """
        Segments a single repetition based on vertical hip movement.
        This is a rule-based approach suitable for exercises like squats or deadlifts.

        Args:
            landmarks: A list of pose landmarks for each frame.
            fps: The frames per second of the video.

        Returns:
            A tuple of (start_frame, end_frame) for the first complete repetition, or None if not found.
        """
        if not landmarks:
            return None

        # Use the midpoint of the hips as the tracking point
        hip_y_coords = []
        for lms in landmarks:
            if lms:
                left_hip = lms.landmark[self.mp_pose.PoseLandmark.LEFT_HIP]
                right_hip = lms.landmark[self.mp_pose.PoseLandmark.RIGHT_HIP]
                # We care about normalized Y, which is screen-based (0=top, 1=bottom)
                hip_y_coords.append((left_hip.y + right_hip.y) / 2)
            else:
                # If no landmarks detected, append a value that won't interfere
                hip_y_coords.append(-1)

        if not any(y > 0 for y in hip_y_coords):
            return None # No hips detected in the entire video

        # Simple smoothing with a moving average to reduce jitter
        window_size = max(1, int(fps / 5)) # ~200ms window
        smoothed_y = np.convolve(hip_y_coords, np.ones(window_size)/window_size, mode='valid')

        # --- State Machine for Repetition Detection ---
        # We are looking for a trough -> peak -> trough sequence.
        # Since Y increases downwards, a "trough" is a high Y value (low point of squat)
        # and a "peak" is a low Y value (high point of squat).
        
        state = "SEARCHING_FOR_PEAK" # Start by assuming user is standing
        start_frame_index = -1
        peak_frame_index = -1
        
        # We'll analyze the smoothed data, but map indices back to original frame count
        offset = (window_size - 1) // 2

        for i in range(1, len(smoothed_y) - 1):
            # Find a local minimum (a peak in the movement, e.g., standing tall)
            is_peak = smoothed_y[i] < smoothed_y[i-1] and smoothed_y[i] < smoothed_y[i+1]
            
            # Find a local maximum (a trough in the movement, e.g., bottom of squat)
            is_trough = smoothed_y[i] > smoothed_y[i-1] and smoothed_y[i] > smoothed_y[i+1]

            if state == "SEARCHING_FOR_PEAK" and is_peak:
                start_frame_index = i + offset
                state = "SEARCHING_FOR_TROUGH"
                continue

            if state == "SEARCHING_FOR_TROUGH" and is_trough:
                # We found the bottom of the movement
                peak_frame_index = i + offset
                state = "SEARCHING_FOR_RETURN_PEAK"
                continue

            if state == "SEARCHING_FOR_RETURN_PEAK" and is_peak:
                # We found the end of the repetition
                end_frame_index = i + offset
                
                # Basic validation: ensure the rep took a reasonable amount of time
                duration_frames = end_frame_index - start_frame_index
                if 0.5 * fps < duration_frames < 10 * fps: # Rep between 0.5s and 10s
                    return start_frame_index, end_frame_index
                else: # Reset and keep searching
                    start_frame_index = end_frame_index
                    state = "SEARCHING_FOR_TROUGH"

        return None # No complete repetition found

    def _generate_gif(self, video_path: str, start_frame: int, end_frame: int, fps: float) -> str:
        """
        Generates a looping GIF from a segment of the video.

        Args:
            video_path: Path to the source video.
            start_frame: The starting frame of the segment.
            end_frame: The ending frame of the segment.
            fps: The video's frames per second.

        Returns:
            The file path of the generated GIF.
        """
        start_time = start_frame / fps
        duration = (end_frame - start_frame) / fps

        output_filename = f"{uuid.uuid4()}.gif"
        output_path = os.path.join(OUTPUT_DIR, output_filename)

        try:
            (
                ffmpeg
                .input(video_path, ss=start_time, t=duration)
                .filter('fps', fps=15)
                .filter('scale', 480, -1, flags='lanczos')
                .output(output_path, format='gif', loop=0) # loop=0 means infinite loop
                .run(capture_stdout=True, capture_stderr=True, overwrite_output=True)
            )
        except ffmpeg.Error as e:
            print('ffmpeg stdout:', e.stdout.decode('utf8'))
            print('ffmpeg stderr:', e.stderr.decode('utf8'))
            raise IOError("Failed to generate GIF with ffmpeg.") from e

        return output_path

    def _match_exercise(self, landmarks_segment: List[Any]) -> str:
        """
        Placeholder for matching the movement against a database of exercise signatures.
        
        In a real implementation, this would involve:
        1. Calculating key joint angles (e.g., knee, hip, elbow) for each frame in the segment.
        2. Normalizing the sequence of angles.
        3. Using a similarity metric (like Dynamic Time Warping - DTW) to compare against
           pre-recorded signatures in the `exercise_db.json`.

        For now, it returns "Unknown".
        """
        # TODO: Implement exercise signature matching
        return "Unknown Custom Exercise"

    def process_video(self, video_path: str) -> Dict[str, Any]:
        """
        The main public method to process a video file.

        Args:
            video_path: The full path to the uploaded video file.

        Returns:
            A dictionary containing the processing results.
        """
        try:
            # 1. Extract landmarks from the entire video
            landmarks, fps = self._extract_landmarks(video_path)
            if not landmarks or fps == 0:
                return {"status": "error", "message": "Could not process video or extract landmarks."}

            # 2. Segment one full repetition
            rep_segment = self._segment_repetition_by_hip_movement(landmarks, fps)
            if not rep_segment:
                return {"status": "error", "message": "Could not detect a full exercise repetition."}
            
            start_frame, end_frame = rep_segment

            # 3. Generate a GIF of the segmented repetition
            gif_path = self._generate_gif(video_path, start_frame, end_frame, fps)

            # 4. (Placeholder) Match the exercise
            segmented_landmarks = landmarks[start_frame:end_frame]
            exercise_name = self._match_exercise(segmented_landmarks)

            return {
                "status": "success",
                "gif_path": gif_path,
                "exercise_name": exercise_name,
                "duration_seconds": (end_frame - start_frame) / fps
            }

        except (IOError, ffmpeg.Error) as e:
            # Log the error properly in a real application
            print(f"Error processing video {video_path}: {e}")
            return {"status": "error", "message": str(e)}
        except Exception as e:
            print(f"An unexpected error occurred during video processing: {e}")
            return {"status": "error", "message": "An unexpected error occurred."}