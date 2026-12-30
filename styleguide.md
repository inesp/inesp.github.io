---
layout: page
title: Style Guide
permalink: /styleguide/
sitemap: false
noindex: true
---

A reference of custom CSS classes available for use in blog posts.

---

## Callout Classes

### `.box` - Hint/Callout Box

A red-bordered box for hints, tips, or important notes.

**Usage:**
```markdown
{:.box}
This is a hint or important note that deserves attention.
```

**Example:**

{:.box}
This is a hint or important note that deserves attention.

---

### `.box-yellow` - Yellow Callout Box

Same as `.box`, with a yellow border.

**Usage:**
```markdown
{:.box-yellow}
This is a hint or important note that deserves attention.
```

**Example:**

{:.box-yellow}
This is a hint or important note that deserves attention.

---

### `.box-blue` - Blue Callout Box

Same as `.box`, with a blue border.

**Usage:**
```markdown
{:.box-blue}
This is a hint or important note that deserves attention.
```

**Example:**

{:.box-blue}
This is a hint or important note that deserves attention.

---

### `.box-teal` - Teal Callout Box

Same as `.box`, with a teal border.

**Usage:**
```markdown
{:.box-teal}
This is a hint or important note that deserves attention.
```

**Example:**

{:.box-teal}
This is a hint or important note that deserves attention.

---

### `.rabbit-hole` - Expandable Tangent

A collapsible details element with a decorative bunny, for tangential content.

**Usage:**
```html
<details markdown="1" class="rabbit-hole">
<summary>Rabbit hole: A deeper dive into something</summary>

The expanded content goes here...

</details>
```

**Example:**

<details markdown="1" class="rabbit-hole">
<summary>Rabbit hole: A deeper dive into something</summary>

This is where you put content that's interesting but tangential to the main point. The reader can expand it if curious.

</details>

---

### `.code-details` - Expandable Code/Implementation

A collapsible details element with a `</>` code symbol, for full implementation details.

**Usage:**
```html
<details class="code-details" markdown="1">
<summary>Full implementation: description here</summary>

# The full code goes here...

</details>
```

**Example:**

<details class="code-details" markdown="1">
<summary>Full implementation: the complete function</summary>

```python
def example_function():
    """This is where the full implementation goes."""
    return "Hello, world!"
```

</details>

---

## List Classes

### `.steps` - Numbered Steps

A numbered list with green leaf markers joined by a thin line. Good for a short chain of reasoning, where each step leads to the next.

**Usage:**
```markdown
- Who signs up for a bootcamp? Mostly people who just lost their job.
- When do they sign up? Right at their worst moment.
- What happens next? Most of them find a job, bootcamp or no bootcamp.
- And who gets the credit? The bootcamp.
{:.steps}
```

**Example:**

- Who signs up for a bootcamp? Mostly people who just lost their job.
- When do they sign up? Right at their worst moment.
- What happens next? Most of them find a job, bootcamp or no bootcamp.
- And who gets the credit? The bootcamp.
{:.steps}

---

## Table Classes

### `.table-small` - Compact Table

Reduces cell padding for more compact tables.

**Usage:**
```markdown
{:.table-small}
| Col A | Col B | Col C |
|-------|-------|-------|
| 1     | 2     | 3     |
```

**Example:**

{:.table-small}
| Col A | Col B | Col C |
|-------|-------|-------|
| 1     | 2     | 3     |
| 4     | 5     | 6     |

---

### `.first-column` - Emphasize First Column

Bold first column with a right border, for key/label data.

**Usage:**
```markdown
{:.first-column}
| Key     | Value        |
|---------|--------------|
| Name    | Alice        |
| Role    | Engineer     |
```

**Example:**

{:.first-column}
| Key     | Value        |
|---------|--------------|
| Name    | Alice        |
| Role    | Engineer     |
| Level   | Senior       |

---

### `.last-column` - Emphasize Last Column

Bold, right-aligned last column with a left border, for totals/summary data.

**Usage:**
```markdown
{:.last-column}
| Item    | Qty | Total |
|---------|-----|-------|
| Apples  | 5   | $10   |
| Oranges | 3   | $6    |
```

**Example:**

{:.last-column}
| Item    | Qty | Total |
|---------|-----|-------|
| Apples  | 5   | $10   |
| Oranges | 3   | $6    |

---

### `.last-row` - Emphasize Last Row

Bold last row with a top border, for totals/summary rows.

**Usage:**
```markdown
{:.last-row}
| Item    | Amount |
|---------|--------|
| Revenue | $100   |
| Costs   | $40    |
| Profit  | $60    |
```

**Example:**

{:.last-row}
| Item    | Amount |
|---------|--------|
| Revenue | $100   |
| Costs   | $40    |
| Profit  | $60    |

---

### Combined Table Classes

You can combine table classes for more complex styling.

**Usage:**
```markdown
{:.table-small .first-column .last-row}
| Metric   | Q1  | Q2  | Q3  | Total |
|----------|-----|-----|-----|-------|
| Sales    | 10  | 15  | 20  | 45    |
| Returns  | 2   | 1   | 3   | 6     |
| Net      | 8   | 14  | 17  | 39    |
```

**Example:**

{:.table-small .first-column .last-row}
| Metric   | Q1  | Q2  | Q3  | Total |
|----------|-----|-----|-----|-------|
| Sales    | 10  | 15  | 20  | 45    |
| Returns  | 2   | 1   | 3   | 6     |
| Net      | 8   | 14  | 17  | 39    |

---

## Image Classes

### `.w-65` - 65% Width

Sets image to 65% width on desktop, 100% on mobile.

**Usage:**
{% raw %}
```liquid
{% include image.html src="/path/to/image.png" class="w-65" %}
```
{% endraw %}

---

### `.full-width` - Full Width

Sets image to 100% width.

**Usage:**
{% raw %}
```liquid
{% include image.html src="/path/to/image.png" class="full-width" %}
```
{% endraw %}

---

### `.breakout` - Wider Than the Reading Column

Lets an image break out of the 800px reading column: up to 12rem wider (6rem per side), centered, capped at the viewport. Falls back to normal 100% width on screens under 992px. For wide figures (dashboards, side-by-side tables) whose text gets too small at column width.

**Usage:**
```markdown
![my-figure](/assets/some-series/my-figure.svg){:.breakout}
```

---

### `.yellow` - Yellow Border

Adds a thick yellow border around the image.

**Usage:**
{% raw %}
```liquid
{% include image.html src="/path/to/image.png" class="yellow" %}
```
{% endraw %}

---

## Email Component

A styled email visualization for illustrating email-related content.

**Usage:**
```html
<div class="email">
  <div class="email-header">
    <div class="email-meta">
      <div class="email-field">
        <span class="field-label">From:</span>
        <span class="field-value">alice@example.com</span>
      </div>
      <div class="email-field">
        <span class="field-label">To:</span>
        <span class="field-value">bob@example.com</span>
      </div>
      <div class="email-field">
        <span class="field-label">Subject:</span>
        <span class="field-value">Quick question</span>
      </div>
    </div>
  </div>
  <div class="email-body">
    <p>Hey Bob,</p>
    <p>Just wanted to check in about the project status.</p>
    <p>Thanks!</p>
  </div>
</div>
```

**Example:**

<div class="email">
  <div class="email-header">
    <div class="email-meta">
      <div class="email-field">
        <span class="field-label">From:</span>
        <span class="field-value">alice@example.com</span>
      </div>
      <div class="email-field">
        <span class="field-label">To:</span>
        <span class="field-value">bob@example.com</span>
      </div>
      <div class="email-field">
        <span class="field-label">Subject:</span>
        <span class="field-value">Quick question</span>
      </div>
    </div>
  </div>
  <div class="email-body">
    <p>Hey Bob,</p>
    <p>Just wanted to check in about the project status.</p>
    <p>Thanks!</p>
  </div>
</div>

---

## Career Icons

Small inline icons defined in `_includes/career_icon.html`, used on the CV timeline, the sidebar, and topic/series pages.

**Usage:**
{% raw %}
```liquid
{% include career_icon.html name="stack" %}
```
{% endraw %}

**Available icons:**

<style>
.icon-styleguide-list { list-style: none; padding: 0; display: flex; flex-wrap: wrap; gap: 0.5rem 1.5rem; }
.icon-styleguide-list li { display: flex; align-items: center; }
</style>

<ul class="icon-styleguide-list">
<li>{% include career_icon.html name="nodes" %} <code>nodes</code></li>
<li>{% include career_icon.html name="magnifier" %} <code>magnifier</code></li>
<li>{% include career_icon.html name="cart" %} <code>cart</code></li>
<li>{% include career_icon.html name="receipt" %} <code>receipt</code></li>
<li>{% include career_icon.html name="blackboard" %} <code>blackboard</code></li>
<li>{% include career_icon.html name="robot" %} <code>robot</code></li>
<li>{% include career_icon.html name="pen" %} <code>pen</code></li>
<li>{% include career_icon.html name="diamond" %} <code>diamond</code></li>
<li>{% include career_icon.html name="mic" %} <code>mic</code></li>
<li>{% include career_icon.html name="hourglass" %} <code>hourglass</code></li>
<li>{% include career_icon.html name="safe" %} <code>safe</code></li>
<li>{% include career_icon.html name="briefcase" %} <code>briefcase</code></li>
<li>{% include career_icon.html name="person" %} <code>person</code></li>
<li>{% include career_icon.html name="stack" %} <code>stack</code></li>
<li>{% include career_icon.html name="tag" %} <code>tag</code></li>
<li>{% include career_icon.html name="cap" %} <code>cap</code></li>
<li>{% include career_icon.html name="api" %} <code>api</code></li>
<li>{% include career_icon.html name="gavel" %} <code>gavel</code></li>
</ul>
