// LATER: decompiled from the live library_util.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.util.emulator
{
   import com.fairygui.Controller;
   import com.fairygui.GComponent;
   import flash.display.Sprite;
   import flash.utils.getQualifiedClassName;
   
   public class SpriteEmulator extends DisplayObjectContainerEmulator
   {
      
      protected var _controller:Controller;
      
      public function SpriteEmulator(param1:*)
      {
         super(param1);
         if(param1 is Sprite || param1 is GComponent)
         {
            return;
         }
         throw new Error("nonsupport type " + getQualifiedClassName(param1) + " only support Sprite and GComponent");
      }
      
      public function get asSprite() : Sprite
      {
         return this._source as Sprite;
      }
      
      override public function set source(param1:*) : void
      {
         var _loc2_:GComponent = null;
         var _loc3_:Controller = null;
         var _loc4_:GComponent = null;
         super.source = param1;
         this._controller = null;
         if(param1 is GComponent)
         {
            _loc2_ = param1 as GComponent;
            _loc3_ = _loc2_.getController("df");
            if(_loc3_ != null)
            {
               _loc3_.setSelectedIndex(1);
               _loc4_ = _loc2_.getChild("item" + _loc3_.selectedIndex) as GComponent;
               if(_loc4_ != null)
               {
                  param1 = _loc4_;
               }
            }
            this._controller = param1.getController("vs") || param1.getController("mc");
         }
      }
   }
}

