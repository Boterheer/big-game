return {
    name = "level building",
    x = 4, y = 4,
    width = 2,
    tileWidth = 16, tileHeight = 16, tileGap = 2,
    tiles = {
        "levelBuilding.ground", "levelBuilding.slope",
        "levelBuilding.breakableBlock", "levelBuilding.foliage",
        "craftingBench"
    },
    specialCase = {
        { "levelBuilding.tree", 52, 16 }
    }
}