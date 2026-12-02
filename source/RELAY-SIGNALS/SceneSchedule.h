#pragma once
#include <math.h>
enum { RelayShortSceneSeconds=22, RelayLexiconSeconds=300, RelayCycleSeconds=366, RelayWordSeconds=11, RelayWordsPerCycle=28 };
typedef struct { int scene; double phase, duration; long long wordSlot; } RelaySceneTiming;
static inline RelaySceneTiming RelayTiming(double elapsed, int fixedScene) {
    elapsed=fmax(0,elapsed);
    if (fixedScene>=1 && fixedScene<=4) {
        int scene=fixedScene-1;
        double duration=scene==3?RelayLexiconSeconds:RelayShortSceneSeconds;
        return (RelaySceneTiming){scene,fmod(elapsed,duration),duration,(long long)(elapsed/RelayWordSeconds)};
    }
    double t=fmod(elapsed,RelayCycleSeconds);
    int scene=t<66?(int)(t/RelayShortSceneSeconds):3;
    double phase=t-scene*RelayShortSceneSeconds;
    double duration=scene==3?RelayLexiconSeconds:RelayShortSceneSeconds;
    return (RelaySceneTiming){scene,phase,duration,(long long)(elapsed/RelayCycleSeconds)*RelayWordsPerCycle+(long long)(phase/RelayWordSeconds)};
}
