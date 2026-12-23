// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.scene.helper
{
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.geom.Point;
   import flash.system.ApplicationDomain;
   import mmo.loader.layer.LayerManager;
   import mmo.loader.scheduler.ResPriority;
   import mmo.loader.scheduler.ResScheduler;
   import mmo.play.scene.SceneManager;
   
   public class ClickedSymbolHelper
   {
      
      private static var _symbolClass:Class;
      
      private static var _clickedList:Array = [];
      
      public function ClickedSymbolHelper()
      {
         super();
      }
      
      public static function addClickedSymbol() : void
      {
         var _loc1_:Point = new Point(LayerManager.stage.mouseX,LayerManager.stage.mouseY);
         _loc1_ = SceneManager.getInstance().loadedSceneInfo.scene.localPointToScene(_loc1_);
         if(_symbolClass != null)
         {
            playClickedSymbol(_loc1_);
            return;
         }
         _clickedList.push(_loc1_);
         if(_clickedList.length == 1)
         {
            ResScheduler.getResource("play_res_scene",onGetResSymbol,"mmo.play_res_scene.ClickedSymbol",null,null,ResPriority.HIGHEST,false);
         }
      }
      
      private static function onGetResSymbol(param1:DisplayObject) : void
      {
         var _loc3_:Point = null;
         _symbolClass = ApplicationDomain.currentDomain.getDefinition("mmo.play_res_scene.ClickedSymbol") as Class;
         var _loc2_:Array = _clickedList.concat();
         _clickedList = [];
         for each(_loc3_ in _loc2_)
         {
            playClickedSymbol(_loc3_);
         }
      }
      
      private static function playClickedSymbol(param1:Point) : void
      {
         var _loc2_:MovieClip = new _symbolClass();
         _loc2_.x = param1.x;
         _loc2_.y = param1.y;
         _loc2_.mouseChildren = false;
         _loc2_.mouseEnabled = false;
         SceneManager.getInstance().loadedSceneInfo.scene.foreGround.addChild(_loc2_);
      }
   }
}

