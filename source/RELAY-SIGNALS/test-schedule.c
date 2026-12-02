#include "SceneSchedule.h"
#include <assert.h>
#include <stdio.h>
int main(void) {
 assert(RelayTiming(0,0).scene==0);
 assert(RelayTiming(21.99,0).scene==0);
 assert(RelayTiming(22,0).scene==1);
 assert(RelayTiming(44,0).scene==2);
 assert(RelayTiming(66,0).scene==3);
 assert(RelayTiming(66,0).duration==300);
 assert(RelayTiming(365.99,0).scene==3);
 assert(RelayTiming(366,0).scene==0);
 for (int c=0;c<4;c++) {
   for (int w=0;w<28;w++) {
      RelaySceneTiming t=RelayTiming(c*366+66+w*11,0);
      assert(t.scene==3 && t.wordSlot==c*28+w);
   }
 }
 assert(RelayTiming(366,4).scene==3);
 assert(RelayTiming(366,4).wordSlot==33);
 puts("PASS: 22+22+22+300 seconds; 28 distinct slots per Lexicon scene; 4 cycles verified.");
}
