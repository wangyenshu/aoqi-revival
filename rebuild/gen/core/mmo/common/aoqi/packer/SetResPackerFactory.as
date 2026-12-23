// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.aoqi.packer
{
   import com.fairygui.GComponent;
   import flash.display.Sprite;
   import flash.geom.Rectangle;
   import flash.text.TextField;
   
   public class SetResPackerFactory
   {
      
      public function SetResPackerFactory()
      {
         super();
      }
      
      public static function newInstance(param1:*) : ISetResPacker
      {
         if(param1 == null || param1 == undefined)
         {
            throw new Error("res is null");
         }
         if(param1 is GComponent)
         {
            return new SetGResPacker(param1);
         }
         return new SetResPacker(param1);
      }
      
      internal static function createDebugWrapTag(param1:Rectangle) : Sprite
      {
         var _loc2_:Sprite = new Sprite();
         var _loc3_:TextField = new TextField();
         _loc3_.selectable = false;
         _loc3_.htmlText = "<font color=\"#FF0000\" size=\"10\">DBG</font>";
         _loc3_.x = param1.x + 10;
         _loc3_.y = param1.y - 10;
         _loc3_.width = 50;
         _loc3_.height = 20;
         _loc2_.graphics.lineStyle(1,16711680);
         _loc2_.graphics.moveTo(param1.x + 10,param1.y);
         _loc2_.graphics.lineTo(param1.x,param1.y);
         _loc2_.graphics.lineTo(param1.x,param1.y + param1.height);
         _loc2_.graphics.lineTo(param1.x + param1.width,param1.y + param1.height);
         _loc2_.graphics.lineTo(param1.x + param1.width,param1.y);
         _loc2_.graphics.lineTo(param1.x + 38,param1.y);
         _loc2_.addChild(_loc3_);
         return _loc2_;
      }
   }
}

