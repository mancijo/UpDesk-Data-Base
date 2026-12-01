# Entity-Relationship Diagram — UpDesk

## Diagram

```mermaid
erDiagram
    User ||--o{ Ticket : "opens"
    User |o--o{ Ticket : "handles"
    Ticket ||--o{ Message : "contains"
    User ||--o{ Message : "sends"

    User {
        int id PK
        varchar name
        varchar email UK
        varchar phone
        varchar department
        varchar role "User, Supervisor, L1, L2, AI"
        varchar password_hash "NULL for AI"
    }

    Ticket {
        int id PK
        int user_id FK "who opened it"
        int support_id FK "who handles it (nullable)"
        varchar title
        text description
        varchar category
        varchar status "Open, In Progress, Resolved..."
        datetime opened_at
    }

    Message {
        int id PK
        int ticket_id FK
        int sender_id FK "who sent it"
        datetime sent_at
        text content
    }
```

## Entities

### User
| Attribute | Type | Key | Notes |
|---|---|---|---|
| id | INT | PK | |
| name | VARCHAR(100) | | required |
| email | VARCHAR(255) | UK | required, unique |
| phone | VARCHAR(15) | | |
| department | VARCHAR(50) | | |
| role | VARCHAR(50) | | User, Supervisor, L1, L2, AI |
| password_hash | VARCHAR(255) | | stores the hash, never the plain password; NULL for the AI user (it can't log in) |

> The User attributes were taken from the current system. Adjust them to your model.

### Ticket
| Attribute | Type | Key | Notes |
|---|---|---|---|
| id | INT | PK | |
| user_id | INT | FK → User.id | requester, required |
| support_id | INT | FK → User.id | support agent, optional until someone takes the ticket |
| title | VARCHAR(255) | | required |
| description | TEXT | | required |
| category | VARCHAR(100) | | required |
| status | VARCHAR(20) | | default "Open" |
| opened_at | DATETIME | | default: current date/time |

### Message
| Attribute | Type | Key | Notes |
|---|---|---|---|
| id | INT | PK | |
| ticket_id | INT | FK → Ticket.id | required |
| sender_id | INT | FK → User.id | required |
| sent_at | DATETIME | | default: current date/time |
| content | TEXT | | required |

## Relationships

| Relationship | Cardinality | Reading |
|---|---|---|
| User **opens** Ticket | 1 : N | A user opens zero or many tickets; each ticket has exactly one requester. |
| User **handles** Ticket | 0..1 : N | A support user handles zero or many tickets; a ticket has at most one support agent (it may have none yet). |
| Ticket **contains** Message | 1 : N | A ticket has zero or many messages; each message belongs to exactly one ticket. |
| User **sends** Message | 1 : N | A user sends zero or many messages; each message has exactly one sender. |

## Notation legend (crow's foot)

| Symbol | Meaning |
|---|---|
| `\|\|` | exactly one |
| `\|o` | zero or one |
| `o{` | zero or many |
| `\|{` | one or many |

## Notes

- **The AI is a User with `role = 'AI'`.** It makes the first contact by sending messages (`Message.sender_id`) and can be set as `Ticket.support_id` while it handles the ticket. It has no password, so it can't log in.
- **Ticket has two FKs to User** (`user_id` and `support_id`). That is why the diagram shows two different relationships between the same entities.
- **`USER` is a reserved word in SQL Server.** When you create the tables, name them in the plural (`users`, `tickets`, `messages`) or write `[User]` in brackets.
- **Attachments removed**, as decided.
