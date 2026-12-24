// LATER: decompiled from the live npc/npcservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.npcservice.handler
{
   import flash.display.Sprite;
   import flash.geom.Point;
   import flash.text.TextField;
   import mmo.npcservice.data.ChoiceTextField;
   
   public class ChoicePlaceHandler
   {
      
      private static const jgX:Number = 250;
      
      private static const jgY:Number = 30;
      
      public function ChoicePlaceHandler()
      {
         super();
      }
      
      public static function setChoicePlace(param1:Sprite, param2:Array) : void
      {
         var _loc5_:ChoiceTextField = null;
         var _loc8_:TextField = null;
         var _loc9_:int = 0;
         var _loc10_:Sprite = null;
         var _loc3_:int = 0;
         var _loc4_:Array = [];
         var _loc6_:* = 0;
         while(_loc6_ < param2.length)
         {
            _loc5_ = param2[_loc6_];
            _loc8_ = _loc5_.textField;
            if(_loc8_.numLines > 1)
            {
               _loc3_ = int((_loc3_ + 1) / 2) * 2;
               _loc9_ = _loc3_ + (_loc8_.numLines - 1) * 2;
            }
            else if(_loc8_.textWidth >= 200)
            {
               _loc3_ = int((_loc3_ + 1) / 2) * 2;
               _loc9_ = _loc3_ + 2;
            }
            else
            {
               _loc9_ = _loc3_ + 1;
            }
            _loc4_.push(new Point(jgX * (_loc3_ % 2),jgY * int(_loc3_ / 2)));
            _loc3_ = _loc9_;
            _loc6_++;
         }
         var _loc7_:* = 0;
         while(_loc7_ < param2.length)
         {
            _loc5_ = param2[_loc7_];
            _loc10_ = _loc5_.textfieldSprite;
            _loc10_.x = Point(_loc4_[_loc7_]).x;
            _loc10_.y = Point(_loc4_[_loc7_]).y;
            param1.addChild(_loc10_);
            _loc7_++;
         }
      }
   }
}

