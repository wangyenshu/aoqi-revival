// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.scene.helper.player
{
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.display.DisplayObject;
   import mmo.common.DisplayUtil;
   import mmo.loader.scheduler.ResPriority;
   import mmo.loader.scheduler.ResScheduler;
   
   public class SelectedSymbolHelper
   {
      
      private static var _symbolBitmapData:BitmapData = null;
      
      private static var _containerList:Array = [];
      
      public function SelectedSymbolHelper()
      {
         super();
      }
      
      public static function addSelectedSymbol(param1:Bitmap) : void
      {
         if(_symbolBitmapData != null)
         {
            setSymbolForContainer(param1);
            return;
         }
         _containerList.push(param1);
         if(_containerList.length == 1)
         {
            ResScheduler.getResource("play_res",onGetResSymbol,"mmo.play_res.SelectedSymbol",null,null,ResPriority.HIGHEST,false);
         }
      }
      
      private static function onGetResSymbol(param1:DisplayObject) : void
      {
         var _loc4_:Bitmap = null;
         var _loc2_:Bitmap = DisplayUtil.cacheAsBitmap(param1);
         _symbolBitmapData = _loc2_.bitmapData;
         var _loc3_:Array = _containerList.concat();
         _containerList = [];
         for each(_loc4_ in _loc3_)
         {
            setSymbolForContainer(_loc4_);
         }
      }
      
      private static function setSymbolForContainer(param1:Bitmap) : void
      {
         param1.bitmapData = _symbolBitmapData;
         param1.x = -_symbolBitmapData.width * 0.5 + 2;
         param1.y = -_symbolBitmapData.height * 0.5 + 5;
      }
   }
}

