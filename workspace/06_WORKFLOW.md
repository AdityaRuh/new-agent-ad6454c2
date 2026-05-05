# Workflow — End-to-End Process Flow

## Workflow Steps

1. **data-writer** → data-writer
2. **intake** → intake-clarify
3. **generate** → architecture-generate (depends on intake)
4. **tradeoff** → tradeoff-optimize (depends on generate)
5. **visualize** → diagram-cost (depends on tradeoff)

## Diagram

```
data-writer → intake → generate → tradeoff → visualize
```
