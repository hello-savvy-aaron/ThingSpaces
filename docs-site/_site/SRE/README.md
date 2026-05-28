# SRE (Site Reliability Engineering) Documentation

This directory contains SRE-related documentation for ThingSpaces, including incident response procedures, post mortems, and reliability best practices.

## Directory Structure

```
docs/SRE/
├── README.md                    # This file
├── post_mortems/               # Post-incident analysis documents
│   ├── TEMPLATE.md            # Post mortem template
│   └── YYYY-MM-DD-*.md        # Individual post mortems
└── runbooks/                  # Operational procedures (future)
```

---

## Post Mortem Process

### When to Write a Post Mortem

**MANDATORY - AI Assistants MUST write a post mortem when:**

1. **Deployment Failures**: Any deployment that results in rollback or production incidents
2. **Feature Implementation Failures**: User reports feature not working **3 or more times** after AI claims success
3. **Persistent Bugs**: Same issue reported multiple times despite attempted fixes
4. **Performance Degradation**: Significant performance regressions that reach production
5. **Data Integrity Issues**: Any corruption, loss, or inconsistency in production data
6. **Security Incidents**: Security vulnerabilities discovered or exploited

**RECOMMENDED - AI Assistants SHOULD write a post mortem when:**

- Complex debugging requiring multiple different approaches
- Architectural decisions that proved incorrect
- Technical debt that caused significant implementation delays
- Learning moments that would benefit future development

### Post Mortem Triggers for AI Assistants

**🚨 CRITICAL RULE: After 3 failed attempts, STOP and create post mortem BEFORE continuing**

#### Detection Patterns

Watch for these user feedback patterns:
- "NO CHANGE" / "not working" / "still broken" (3+ times)
- "NOPE" / "nop" (emphatic negative feedback)
- User asks "why isn't this working?" after you claimed success
- User requests trying different approach after 2+ attempts

#### AI Decision Tree

```
User reports feature not working
    ↓
Is this the 1st report?
    → YES: Debug and fix
    → NO: Continue
        ↓
Is this the 2nd report?
    → YES: Question your approach, try alternative
    → NO: Continue
        ↓
Is this the 3rd report?
    → YES: ⚠️ STOP! Create post mortem
    → Document what was tried
    → Analyze why approaches failed
    → Propose alternative solution
    → Get user approval before implementing
```

---

## Post Mortem Template

See [TEMPLATE.md](./post_mortems/TEMPLATE.md) for the standard post mortem format.

### Required Sections

1. **Executive Summary**: Brief overview of incident/issue
2. **Timeline**: Chronological sequence of events with attempts numbered
3. **Root Cause Analysis**: What actually caused the issue
4. **What Went Well**: Positive aspects of response
5. **What Went Wrong**: Mistakes and missed opportunities
6. **Lessons Learned**: Key takeaways for AI and humans
7. **Action Items**: Completed fixes and future improvements
8. **Detection and Prevention**: How to avoid similar issues

---

## AI Assistant Guidelines

### Before Starting Complex Features

1. **Question architectural choices**: Is this the simplest solution?
2. **Test assumptions early**: Validate approach before full implementation
3. **Start simple, add complexity**: Don't over-engineer initially

### During Implementation

1. **Track attempts**: Mentally count how many times user reports "not working"
2. **After 2nd failure**: Explicitly question approach and propose alternative
3. **After 3rd failure**: STOP and write post mortem before continuing
4. **User feedback is truth**: If user says it doesn't work, it doesn't work

### After Completion

1. **Verify success**: Don't claim success until user confirms
2. **Document learnings**: Add to post mortem if complex implementation
3. **Update CLAUDE.md**: Add patterns learned to project documentation

---

## Post Mortem Index

### 2025

- [2025-01-11: Reactive Counter Implementation](./post_mortems/2025-01-11-reactive-counter-implementation.md)
  - **Issue**: Feature reported not working 3 times
  - **Root Cause**: Over-engineered with Action Cable when direct Turbo Streams sufficient
  - **Resolution**: Used multiple Turbo Streams in single response
  - **Key Learning**: Test simplest solution first, Action Cable for multi-user only

---

## Additional Resources

- [Google SRE Book](https://sre.google/sre-book/table-of-contents/)
- [Incident Response Best Practices](https://response.pagerduty.com/)
- [Writing Effective Post Mortems](https://sre.google/sre-book/postmortem-culture/)

---

## Contributing

When adding post mortems:

1. Use the template in `post_mortems/TEMPLATE.md`
2. Name files: `YYYY-MM-DD-brief-description.md`
3. Add entry to "Post Mortem Index" section above
4. Focus on learning, not blame
5. Include specific code examples and file references
