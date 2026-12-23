// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.panel.helper
{
   import flash.display.MovieClip;
   
   public class BarHelper
   {
      
      public function BarHelper()
      {
         super();
      }
      
      public function update(param1:Number, param2:Number, param3:MovieClip) : *
      {
         var _loc4_:* = param1;
         if(_loc4_ < 0)
         {
            _loc4_ = 0;
         }
         if(_loc4_ > param2)
         {
            _loc4_ = param2;
         }
         param3.gotoAndStop(int(param1 / param2 * param3.totalFrames));
      }
      
      public function updateV2(param1:Number, param2:Number, param3:MovieClip) : *
      {
         var _loc4_:int = int(param1 / param2 * (param3.totalFrames - 1)) + 1;
         param3.gotoAndStop(_loc4_);
      }
      
      public function updateV3(param1:Number, param2:MovieClip) : *
      {
         param2.gotoAndStop(param1 + 1);
      }
   }
}

