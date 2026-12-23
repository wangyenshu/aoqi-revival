// LATER: decompiled from the live library_util.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common
{
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.MouseEvent;
   
   public class McButtonHelper
   {
      
      public function McButtonHelper()
      {
         super();
      }
      
      public static function setupMcButton(param1:MovieClip) : void
      {
         param1.mouseChildren = false;
         param1.gotoAndStop(1);
         if(param1.totalFrames != 2)
         {
            throw new Error("Unexpected mc format!");
         }
         param1.addEventListener(MouseEvent.ROLL_OVER,onRollOverMc);
         param1.addEventListener(Event.REMOVED_FROM_STAGE,onRemoveMc);
      }
      
      public static function clearMcButton(param1:MovieClip) : void
      {
         param1.removeEventListener(MouseEvent.ROLL_OVER,onRollOverMc);
         param1.removeEventListener(Event.REMOVED_FROM_STAGE,onRemoveMc);
      }
      
      private static function onRollOverMc(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = param1.currentTarget as MovieClip;
         _loc2_.removeEventListener(MouseEvent.ROLL_OVER,onRollOverMc);
         _loc2_.addEventListener(MouseEvent.ROLL_OUT,onRollOutMc);
         _loc2_.gotoAndStop(2);
      }
      
      private static function onRollOutMc(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = param1.currentTarget as MovieClip;
         _loc2_.removeEventListener(MouseEvent.ROLL_OUT,onRollOutMc);
         _loc2_.addEventListener(MouseEvent.ROLL_OVER,onRollOverMc);
         _loc2_.gotoAndStop(1);
      }
      
      private static function onRemoveMc(param1:Event) : void
      {
         var _loc2_:MovieClip = param1.currentTarget as MovieClip;
         _loc2_.removeEventListener(Event.REMOVED_FROM_STAGE,onRemoveMc);
         _loc2_.removeEventListener(MouseEvent.ROLL_OVER,onRollOverMc);
         _loc2_.removeEventListener(MouseEvent.ROLL_OUT,onRollOutMc);
      }
   }
}

