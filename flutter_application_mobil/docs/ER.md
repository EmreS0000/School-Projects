# DiscoverMe — Data Model (Mermaid ER Diagram)

Below is the Mermaid ER diagram representing the database Collections / Entities and relationships for DiscoverMe — Personal Place Explorer.

```mermaid
erDiagram
    USER {
        string id PK "UID (firebase auth or local)"
        string displayName
        string email
        string avatarUrl
        datetime createdAt
    }

    PLACE {
        string id PK
        string ownerId FK "-> USER.id"
        string title
        string description
        string categoryId FK "-> PLACE_CATEGORY.id"
        datetime createdAt
        datetime updatedAt
        bool isFavorite
    }

    PLACE_LOCATION {
        string id PK
        string placeId FK "-> PLACE.id"
        decimal latitude
        decimal longitude
        string address
        string placeIdExternal
    }

    PLACE_PHOTO {
        string id PK
        string placeId FK "-> PLACE.id"
        string url
        string storagePath
        string mimeType
        datetime createdAt
        string caption
    }

    PLACE_CATEGORY {
        string id PK
        string name
        string color
        string icon
    }

    PLACE_TAG {
        string id PK
        string name
    }

    PLACE_TAG_RELATION {
        string id PK
        string placeId FK "-> PLACE.id"
        string tagId FK "-> PLACE_TAG.id"
    }

    PLACE_NOTE {
        string id PK
        string placeId FK "-> PLACE.id"
        string content
        datetime createdAt
        datetime updatedAt
    }

    PLACE_RATING {
        string id PK
        string placeId FK "-> PLACE.id"
        string userId FK "-> USER.id"
        int rating  "1..5"
        string review
        datetime createdAt
    }

    VISIT_HISTORY {
        string id PK
        string placeId FK "-> PLACE.id"
        string userId FK "-> USER.id"
        datetime visitedAt
        string notes
    }

    FAVORITE_PLACE {
        string id PK
        string placeId FK "-> PLACE.id"
        string userId FK "-> USER.id"
        datetime favoritedAt
    }

    APP_SETTINGS {
        string id PK
        string userId FK "-> USER.id"
        json settings
        datetime updatedAt
    }

    %% Relationships
    USER ||--o{ PLACE : owns
    PLACE ||--o{ PLACE_PHOTO : has
    PLACE ||--o{ PLACE_LOCATION : has
    PLACE ||--o{ PLACE_NOTE : has
    PLACE ||--o{ PLACE_RATING : has
    PLACE ||--o{ VISIT_HISTORY : has
    PLACE ||--o{ PLACE_TAG_RELATION : tagged_with
    PLACE_TAG ||--o{ PLACE_TAG_RELATION : tag_of
    USER ||--o{ PLACE_RATING : rates
    USER ||--o{ VISIT_HISTORY : visits
    USER ||--o{ FAVORITE_PLACE : favorites
    PLACE ||--o{ FAVORITE_PLACE : favorited_by
    USER ||--o{ APP_SETTINGS : owns
    PLACE_CATEGORY ||--o{ PLACE : categorizes
```

Notes:
- Normalization: photos, tags, notes and ratings are separate collections referencing `placeId`.
- `USER` is optionally linked to Firebase Auth; local-only use uses an internal UID.
- `APP_SETTINGS` stores per-user preferences and app-level toggles (map style, offline sync, etc.).

This model satisfies the requirement of 10+ collections and follows normalization and clear naming conventions.
