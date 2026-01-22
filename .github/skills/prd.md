---
name: create-prd
description: Create a Product Requirements Document (PRD) in Ralph-compatible JSON format. Use this when asked to create a PRD, plan a feature, or set up tasks for autonomous development.
---

# Create PRD Skill

When asked to create a PRD or plan a feature, follow this process:

## Step 1: Gather Requirements

Ask clarifying questions to understand:
1. What is the feature/project?
2. What problem does it solve?
3. Who is the target user?
4. What are the technical constraints (language, framework, APIs)?
5. What are the success criteria?

## Step 2: Break Down into User Stories

Create small, atomic user stories. Each story should:
- Be completable in ONE context window (15-30 minutes of work)
- Have clear acceptance criteria
- Be independently testable

### Story Size Guidelines

**Good (small, atomic):**
- "Create database schema for users table"
- "Add GET /health endpoint"
- "Implement login form validation"

**Bad (too big - split these):**
- "Build authentication system"
- "Create the dashboard"
- "Implement API"

## Step 3: Output Format

Create a `prd.json` file with this exact structure:
```json
{
  "branchName": "feature/[feature-name]",
  "description": "[One-line description of the feature]",
  "userStories": [
    {
      "id": "US-001",
      "title": "[Short action-oriented title]",
      "description": "As a [user type], I want [feature] so that [benefit].",
      "acceptanceCriteria": [
        "Criterion 1 - specific and testable",
        "Criterion 2 - specific and testable",
        "All tests pass"
      ],
      "priority": 1,
      "passes": false,
      "notes": ""
    }
  ]
}
```

### Field Definitions

- **branchName**: Git branch for this feature (e.g., "feature/user-auth")
- **description**: One-line summary of the entire feature
- **userStories**: Array of tasks to implement
  - **id**: Unique identifier (US-001, US-002, etc.)
  - **title**: Short, action-oriented title
  - **description**: User story format: "As a [user], I want [X] so that [Y]"
  - **acceptanceCriteria**: Array of specific, testable criteria
  - **priority**: 1 = highest priority (do first), increment for later tasks
  - **passes**: Always start as `false` (Ralph sets to `true` when done)
  - **notes**: Empty string (Ralph adds notes if stuck)

## Step 4: Order Stories by Dependencies

Stories should be ordered so that:
1. Foundation/setup tasks come first (priority 1, 2, 3...)
2. Core functionality next
3. Tests and polish last
4. No story depends on a later story

## Example Output

For "Build a todo API":
```json
{
  "branchName": "feature/todo-api",
  "description": "REST API for managing todo items",
  "userStories": [
    {
      "id": "US-001",
      "title": "Initialize Node.js project",
      "description": "As a developer, I need a configured project to build on.",
      "acceptanceCriteria": [
        "package.json exists with name and version",
        "express installed as dependency",
        "src/ directory created"
      ],
      "priority": 1,
      "passes": false,
      "notes": ""
    },
    {
      "id": "US-002",
      "title": "Create health check endpoint",
      "description": "As an operator, I want to verify the service is running.",
      "acceptanceCriteria": [
        "GET /health returns 200",
        "Response body is { status: 'ok' }",
        "Server starts without errors"
      ],
      "priority": 2,
      "passes": false,
      "notes": ""
    }
  ]
}
```

## Important Rules

1. **Keep stories small** - If you can't describe it in 2-3 sentences, split it
2. **Include test criteria** - Every story should have "tests pass" or equivalent
3. **Be specific** - "Add button" is bad, "Add blue Submit button to login form" is good
4. **Order matters** - Priority 1 tasks must not depend on priority 2 tasks
5. **Start with passes: false** - Always