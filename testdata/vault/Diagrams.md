# Diagrams

```mermaid
flowchart LR
    A[Seed] -->|grows into| B[Plant]
```

## A longer one

```mermaid
flowchart TD
    plan[Plan the beds] --> soil{Is the soil warm?}
    soil -->|yes| sow[Sow the beans]:::key
    soil -->|not yet| wait([Wait a week])
    wait --> soil
    sow --> water[(Rain barrel)]
    subgraph Shed
        water --> can((Can))
        can -.-> tools[Tools and<br>twine]
    end
    tools ==> harvest{{Harvest}}
```

## Shares

```mermaid
pie showData
    title Beds
    "beans" : 3
    "herbs" : 1
```

## Numbers

```mermaid
xychart-beta
    title "Rain and harvest"
    x-axis [April, May, June, July, August, September]
    y-axis "Litres" 0 --> 120
    bar "Rain" [40, 62, 85, 110, 71, 30]
    line "Harvest" [0, 12, 35, 80, 95, 60]
```

```mermaid
xychart-beta horizontal
    title "Seeds per packet"
    x-axis [Beans, "Sweet peas, climbing", Carrots, Lettuce]
    y-axis "Seeds" 0 --> 1500
    bar [45, 30, 1250, 900]
```

## What to do first

```mermaid
quadrantChart
    title Garden jobs
    x-axis Little work --> Much work
    y-axis Small gain --> Large gain
    quadrant-1 Plan for it
    quadrant-2 Do it now
    quadrant-3 When it rains
    quadrant-4 Leave it
    Mulch the beds: [0.25, 0.8]
    Water the beans: [0.3, 0.76]
    New greenhouse: [0.9, 0.85]
    Paint the fence: [0.75, 0.2]
    Sort the seeds: [0.2, 0.3]
```

## Sequence

```mermaid
sequenceDiagram
    autonumber
    participant G as Gardener
    actor N as Neighbour
    participant B as Bed
    G->>+B: water
    B-->>-G: grows
    Note over G,N: They share one hose
    loop every evening
        G->>N: may I have the hose?
        alt it is free
            N-->>G: here you are
        else it is in use
            N--xG: later
        end
    end
    G->>G: rests
```

## States

```mermaid
stateDiagram-v2
    [*] --> Seed
    Seed --> Seedling : warm soil
    Seedling --> Plant
    state Plant {
        Leaves --> Flower
        Flower --> Fruit : bees
    }
    state enough <<choice>>
    Plant --> enough
    enough --> Compost : frost
    enough --> Seed : saved
    Compost --> [*]
```

## A plan

```mermaid
gantt
    title Spring in the garden
    dateFormat YYYY-MM-DD
    excludes weekends
    section Beds
    Dig the south bed   :done, dig, 2026-03-02, 5d
    Spread the compost  :active, spread, after dig, 4d
    Mend the fence      :crit, 2026-03-10, 8d
    section Plants
    Sow beans           :sow, after spread, 3d
    Beans are up        :milestone, after sow, 0d
    Water every evening :after sow, 2w
```

## Not drawn yet

```mermaid
erDiagram
    GARDENER ||--o{ BED : waters
```

```mermaid
flowchart TD
    A --> B
    B --> [
```

## Drawings and canvases

![[Pond.excalidraw]]

![[Garden map.canvas]]

And a link to the [[Garden map.canvas|map of the garden]].

## A graph

```graph
title: What feeds what
[Soil]
Compost -> Raised beds: feeds
Worms -> Compost
Leaves -> Compost
Rain -> Pond
[Plants]
Raised beds -> Beans
Raised beds -> Tomatoes
Beans -- Sweet peas
Tomatoes -- বেগুন
[Animals]
Bees -> Beans: visit
Bees -> Tomatoes
Frogs -> Slugs: eat
Pond -> Frogs
Slugs -> Tomatoes: spoil
```
