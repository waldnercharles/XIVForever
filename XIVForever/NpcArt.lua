local _, xiv = ...

xiv.NPC_ART = {
    quest = { cell = 128, width = 1024, height = 512, cells = {
        main = {
            offer = { 0, 0, 0.023 },
            again = { 128, 0, 0.023 },
            next = { 256, 0, 0.023 },
            target = { 384, 0, 0.398 },
            report = { 512, 0, 0.023 },
            offerLocked = { 640, 0, 0.023 },
            againLocked = { 768, 0, 0.023 },
            nextLocked = { 896, 0, 0.023 },
            reportLocked = { 0, 128, 0.023 },
        },
        side = {
            offer = { 128, 128, 0.094 },
            again = { 256, 128, 0.094 },
            next = { 384, 128, 0.094 },
            target = { 512, 128, 0.484 },
            report = { 640, 128, 0.094 },
            offerLocked = { 768, 128, 0.055 },
            againLocked = { 896, 128, 0.055 },
            nextLocked = { 0, 256, 0.055 },
            reportLocked = { 128, 256, 0.055 },
        },
        feature = {
            offer = { 256, 256, 0.094 },
            again = { 384, 256, 0.094 },
            next = { 512, 256, 0.094 },
            target = { 640, 256, 0.484 },
            report = { 768, 256, 0.094 },
            offerLocked = { 896, 256, 0.055 },
            againLocked = { 0, 384, 0.055 },
            nextLocked = { 128, 384, 0.055 },
            reportLocked = { 256, 384, 0.055 },
        },
    } },
}
