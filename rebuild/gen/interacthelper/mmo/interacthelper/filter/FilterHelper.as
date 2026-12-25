// LATER: decompiled from the live interact/interacthelper (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.interacthelper.filter
{
   import com.greensock.TweenLite;
   import com.greensock.easing.Linear;
   import flash.display.DisplayObject;
   import mmo.common.DisplayUtil;
   import mmo.common.utils.panel.PanelEffect;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   
   public class FilterHelper
   {
      
      public function FilterHelper()
      {
         super();
      }
      
      public static function setFilterMovie(param1:DisplayObject) : void
      {
         if(param1 == null)
         {
            return;
         }
         var _loc2_:Number = param1.x;
         var _loc3_:Number = param1.y;
         param1.x -= 300;
         var _loc4_:Number = 0.1;
         TweenLite.to(param1,_loc4_,{
            "x":_loc2_,
            "ease":Linear.easeNone
         });
      }
      
      public static function filterDisappearMovie(param1:DisplayObject, param2:Boolean) : void
      {
         var orgx:Number;
         var orgy:Number;
         var t:Number;
         var mc:DisplayObject = param1;
         var isContainerAdd:Boolean = param2;
         if(mc == null)
         {
            return;
         }
         orgx = mc.x - 300;
         orgy = mc.y;
         t = 0.1;
         TweenLite.to(mc,t,{
            "x":orgx,
            "onComplete":function():void
            {
               if(isContainerAdd)
               {
                  DisplayUtil.stopAndRemove(mc);
               }
               else
               {
                  ModalDialogManager.getInstance().removeModalDialog(mc,PanelEffect.NONE);
               }
            },
            "ease":Linear.easeNone
         });
      }
      
      public static function petAppearMovie(param1:DisplayObject) : *
      {
         if(param1 == null)
         {
            return;
         }
         var _loc2_:Number = 0.2;
         param1.scaleX = param1.scaleY = 0.1;
         TweenLite.to(param1,_loc2_,{
            "scaleX":1,
            "scaleY":1,
            "ease":Linear.easeNone
         });
      }
   }
}

