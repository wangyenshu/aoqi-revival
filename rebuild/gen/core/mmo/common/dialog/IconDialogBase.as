// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.dialog
{
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   
   public class IconDialogBase extends DialogBase
   {
      
      public function IconDialogBase(param1:Sprite, param2:String, param3:DisplayObject)
      {
         super(param1,param2);
         var _loc4_:Sprite = this._res.getChildByName("logo") as Sprite;
         param3.scaleY = _loc4_.height / param3.height;
         if(param3.width * param3.scaleY > _loc4_.width)
         {
            param3.scaleX = _loc4_.width / param3.width;
            param3.scaleY = param3.scaleX;
         }
         else
         {
            param3.scaleX = param3.scaleY;
         }
         param3.x = (_loc4_.width - param3.width) / 2;
         param3.y = (_loc4_.height - param3.height) / 2;
         _loc4_.addChild(param3);
      }
   }
}

