# Sample Dogfood Report: Resource Management

> This is a sanitized example of what the exploratory testing (dogfood) phase produces.

| Field | Value |
|-------|-------|
| **Date** | 2026-04-16 |
| **App URL** | http://localhost:3000/resources |
| **Scope** | Resource Management — full exploration |

## Summary

| Severity | Count |
|----------|-------|
| Critical | 0 |
| High | 1 |
| Medium | 3 |
| Low | 1 |
| **Total** | **5** |

## Issues

### ISSUE-001: Long name overflows table row height

| Field | Value |
|-------|-------|
| **Severity** | high |
| **Category** | visual |

**Description**

A name field with 128 characters displays fully expanded in the table, pushing row height to ~200px (normal is ~40px). This severely impacts layout readability.

**Expected**: Text should be truncated with `text-overflow: ellipsis`, full content shown on hover via tooltip.

**Repro Steps**

1. Navigate to /resources
2. **Observe:** Row with long name has 5x normal height, squeezing other rows

---

### ISSUE-002: Long remark text not truncated

| Field | Value |
|-------|-------|
| **Severity** | medium |
| **Category** | visual |

**Description**

Remark column contains extremely long text (160+ digit numbers, repeated strings of 300+ characters) displayed without any truncation, causing the column to expand and distort the table layout.

---

### ISSUE-003: Test data visible in environment

| Field | Value |
|-------|-------|
| **Severity** | medium |
| **Category** | content |

**Description**

Table contains obvious test/debug data that should have been cleaned:
- XSS test payload: `<script>alert('xss')</script>`
- Boundary test: 128 repeated characters
- Debug strings: repeated developer identifiers
- Non-standard IDs: `222222222222222222222222`

---

### ISSUE-004: Name field allows 128 characters with no UX warning

| Field | Value |
|-------|-------|
| **Severity** | medium |
| **Category** | ux |

**Description**

Edit dialog shows `128 / 128` character count, meaning maxlength is set to 128. But 128 characters causes severe layout issues in the table (see ISSUE-001). Recommended: reduce to 30-50 characters, or add truncation in table display.

---

### ISSUE-005: Missing primary ID in some rows

| Field | Value |
|-------|-------|
| **Severity** | low |
| **Category** | content |

**Description**

Some rows in the table have empty primary ID column — only showing "1 line" and "Enabled". As a primary identifier field, primary ID should never be empty.

---

## Key Takeaway

> These 5 issues were found by AI exploratory testing in a single session. **None of them would be caught by Playwright regression tests**, because they are visual/UX/content issues, not functional failures. This demonstrates why exploratory + regression testing must work together.
