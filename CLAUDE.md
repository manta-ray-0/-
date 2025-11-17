# CLAUDE.md

**AI Assistant Guide for Repository Development**

This document provides comprehensive guidance for AI assistants (like Claude) working with this codebase. It outlines the repository structure, development workflows, coding conventions, and best practices to follow.

---

## Repository Overview

### Project Status
- **Current State**: New/Empty Repository
- **Primary Language**: TBD
- **Framework/Stack**: TBD
- **Last Updated**: 2025-11-17

### Purpose
[To be filled: Brief description of what this project does]

---

## Directory Structure

```
.
├── .git/                 # Git version control
└── CLAUDE.md            # This file - AI assistant guide
```

**Note**: This repository is currently empty. Update this section as the project structure evolves.

### Expected Structure (To be implemented)
```
├── src/                 # Source code
├── tests/               # Test files
├── docs/                # Documentation
├── config/              # Configuration files
├── scripts/             # Build/deployment scripts
└── README.md            # Project README
```

---

## Development Workflow

### Branch Strategy

**Current Branch**: `claude/claude-md-mi2ihb8x75a8vy4n-01JVyaESnMahdu8hZ1DHgaWr`

#### Branch Naming Conventions
- Feature branches: `feature/<feature-name>`
- Bug fixes: `fix/<bug-description>`
- Claude AI branches: `claude/<session-id>` (auto-generated)

#### Git Operations
1. **Always develop on designated feature branches**
2. **Never push directly to main/master**
3. **Commit frequently** with clear, descriptive messages
4. **Push to remote** when changes are complete

#### Commit Message Format
```
<type>: <subject>

<body (optional)>

<footer (optional)>
```

**Types**: feat, fix, docs, style, refactor, test, chore

**Example**:
```
feat: add user authentication module

Implement JWT-based authentication with refresh tokens.
Includes middleware for route protection.

Closes #123
```

### Pull Request Process
1. Ensure all tests pass
2. Update documentation
3. Request review from team
4. Address feedback
5. Merge when approved

---

## Coding Standards

### General Principles
1. **DRY (Don't Repeat Yourself)**: Avoid code duplication
2. **KISS (Keep It Simple, Stupid)**: Prefer simple solutions
3. **YAGNI (You Aren't Gonna Need It)**: Don't add unnecessary features
4. **Single Responsibility**: Each function/class should do one thing well

### Code Quality Checklist
- [ ] Code is readable and self-documenting
- [ ] Functions are small and focused
- [ ] Variables have descriptive names
- [ ] Comments explain "why", not "what"
- [ ] Error handling is comprehensive
- [ ] Security best practices are followed
- [ ] Performance is considered
- [ ] Code is tested

### Security Guidelines

**CRITICAL**: Always check for and prevent:

1. **Input Validation**
   - Validate all user input
   - Sanitize data before use
   - Use parameterized queries

2. **Common Vulnerabilities (OWASP Top 10)**
   - SQL Injection
   - Cross-Site Scripting (XSS)
   - Cross-Site Request Forgery (CSRF)
   - Insecure Deserialization
   - Security Misconfiguration
   - Sensitive Data Exposure
   - Command Injection
   - Path Traversal
   - Authentication/Authorization flaws

3. **Secrets Management**
   - Never commit secrets, API keys, or passwords
   - Use environment variables
   - Add sensitive files to `.gitignore`

---

## AI Assistant Guidelines

### Before Starting Work

1. **Understand the Context**
   - Read existing documentation
   - Review recent commits
   - Check open issues/PRs
   - Understand the user's goal

2. **Plan Your Approach**
   - Use TodoWrite tool for complex tasks
   - Break down large tasks into steps
   - Identify dependencies
   - Consider edge cases

3. **Verify Permissions**
   - Confirm branch to work on
   - Check if changes need approval
   - Understand deployment implications

### During Development

1. **Follow Existing Patterns**
   - Match existing code style
   - Use established conventions
   - Maintain consistency
   - Don't introduce new patterns without discussion

2. **Test Your Changes**
   - Run existing tests
   - Add new tests for new features
   - Verify edge cases
   - Check for regressions

3. **Document As You Go**
   - Update comments
   - Modify documentation
   - Add JSDoc/docstrings
   - Update this CLAUDE.md if needed

4. **Communicate Clearly**
   - Explain what you're doing
   - Highlight important decisions
   - Ask questions when unclear
   - Provide context in commits

### After Implementation

1. **Review Your Work**
   - Check for security issues
   - Verify functionality
   - Ensure tests pass
   - Review code quality

2. **Commit Properly**
   - Write clear commit messages
   - Group related changes
   - Don't commit debugging code
   - Verify `.gitignore` is working

3. **Document Changes**
   - Update README if needed
   - Add migration notes
   - Document breaking changes
   - Update version numbers

---

## Testing Strategy

### Testing Levels
1. **Unit Tests**: Test individual functions/methods
2. **Integration Tests**: Test component interactions
3. **End-to-End Tests**: Test complete user workflows
4. **Performance Tests**: Check scalability and speed

### Testing Conventions
- Test files should be co-located with source or in `/tests`
- Use descriptive test names
- Follow AAA pattern: Arrange, Act, Assert
- Mock external dependencies
- Aim for meaningful coverage, not 100%

### Running Tests
```bash
# Add commands as project evolves
# Example: npm test, pytest, go test, etc.
```

---

## Build and Deployment

### Build Process
[To be filled: Add build commands and process]

### Environment Configuration
- Development: Local environment
- Staging: Pre-production testing
- Production: Live environment

### Environment Variables
[To be filled: Document required environment variables]

---

## Dependencies and Package Management

### Adding Dependencies
1. Evaluate necessity
2. Check license compatibility
3. Verify security (no known vulnerabilities)
4. Consider bundle size
5. Document in appropriate package file

### Updating Dependencies
1. Review changelogs
2. Test thoroughly
3. Update documentation
4. Monitor for issues

---

## Common Tasks and Commands

### Git Operations
```bash
# Create new branch
git checkout -b feature/my-feature

# Stage changes
git add .

# Commit changes
git commit -m "feat: describe your changes"

# Push to remote
git push -u origin feature/my-feature

# Check status
git status
```

### Development Commands
[To be filled as project develops]

---

## Troubleshooting

### Common Issues
[To be filled: Document common problems and solutions]

### Debug Process
1. Reproduce the issue
2. Check logs/error messages
3. Isolate the problem
4. Test hypothesis
5. Implement fix
6. Verify solution
7. Add regression test

---

## Resources and References

### Documentation
- [Project README](./README.md) (to be created)
- [API Documentation](#) (to be created)
- [Architecture Decisions](#) (to be created)

### External Resources
- [Git Best Practices](https://git-scm.com/book/en/v2)
- [OWASP Top 10](https://owasp.org/www-project-top-ten/)
- [Semantic Versioning](https://semver.org/)

---

## Project-Specific Conventions

### Naming Conventions
[To be filled: Add language/framework specific conventions]

### File Organization
[To be filled: Document how to organize files]

### API Design
[To be filled: REST/GraphQL conventions]

### Database
[To be filled: Schema conventions, migrations]

---

## AI Assistant Checklist

Use this checklist for every task:

### Planning Phase
- [ ] Read and understand the user's request
- [ ] Review relevant code/documentation
- [ ] Create todo list for complex tasks
- [ ] Identify potential issues/blockers
- [ ] Confirm approach with user if unclear

### Implementation Phase
- [ ] Follow existing code patterns
- [ ] Write secure, tested code
- [ ] Add appropriate error handling
- [ ] Update documentation
- [ ] Verify no sensitive data exposed

### Completion Phase
- [ ] Run all tests
- [ ] Review security implications
- [ ] Commit with clear messages
- [ ] Push to correct branch
- [ ] Update todo list
- [ ] Summarize changes for user

---

## Maintenance Notes

### Update This Document When:
- Project structure changes significantly
- New conventions are established
- Build process changes
- Dependencies are added/updated
- Security practices evolve
- Common issues are discovered

### Document History
- **2025-11-17**: Initial creation (Empty repository)

---

## Contact and Support

### Getting Help
[To be filled: Add contact information, Slack channels, etc.]

### Contributing
[To be filled: Link to CONTRIBUTING.md when created]

---

**Last Updated**: 2025-11-17
**Maintained By**: AI Assistants and Development Team
**Version**: 1.0.0 (Initial Template)
