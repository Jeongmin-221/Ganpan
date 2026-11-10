// Google Play for On-device AI pack: only the HY-C model file, delivered on
// demand. No code or native libraries are allowed in AI packs; llama.cpp and
// the app code stay in the base module.
plugins {
    id("com.android.ai-pack")
}

aiPack {
    packName = "hy_mt2_translation"
    dynamicDelivery {
        deliveryType = "on-demand"
    }
}
