// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.bubble
{
   public class TxtPoistionOffsetHelper
   {
      
      public function TxtPoistionOffsetHelper()
      {
         super();
      }
      
      public static function fixPosition(param1:int, param2:Bubble, param3:Number) : void
      {
         switch(param1)
         {
            case BubbleTypes.LEFT_BOTTOM:
               param2.x -= 142.55 * param3;
               break;
            case BubbleTypes.LEFT_TOP:
               param2.x -= 137.9 * param3;
               param2.y -= 38.75 * param3;
               break;
            case BubbleTypes.RIGHT_BOTTOM:
               break;
            case BubbleTypes.RIGHT_TOP:
               param2.y -= 39.7 * param3;
               break;
            case BubbleTypes.LEFT_MIN:
               param2.x -= 137.9 * param3;
               param2.y -= 14.75 * param3;
               break;
            case BubbleTypes.RIGHT_MIN:
               param2.y -= 16.3 * param3;
         }
      }
   }
}

