// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.camera.helper
{
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import mmo.common.event.EnterFrameManager;
   import mmo.loader.LoaderContainer;
   import mmo.loader.layer.LayerManager;
   import mmo.play.player.PlayerManager;
   import mmo.play.player.sceneplayer.PlayerBase;
   import mmo.play.scene.SceneBase;
   import mmo.play.scene.SceneManager;
   import mmo.play.scene.pathfinder.PathFinder;
   
   public class RollScreenHelper
   {
      
      private static var _instance:RollScreenHelper;
      
      private var _pathVector:Vector.<Point>;
      
      private var _callback:Function;
      
      private var _scene:SceneBase;
      
      public function RollScreenHelper()
      {
         super();
      }
      
      public static function get instanece() : RollScreenHelper
      {
         if(_instance == null)
         {
            _instance = new RollScreenHelper();
         }
         return _instance;
      }
      
      public function rollScreen(param1:Point = null, param2:Number = 3, param3:Function = null) : void
      {
         var _loc5_:Number = NaN;
         var _loc6_:Number = NaN;
         if(SceneManager.getInstance().isLoading)
         {
            return;
         }
         this._scene = SceneManager.getInstance().loadedSceneInfo.scene;
         var _loc4_:Point = new Point(this._scene.scrollRect.x,this._scene.scrollRect.y);
         if(param1 == null)
         {
            param1 = this.getMyPlayerTargetPoint();
         }
         if(_loc4_ != param1)
         {
            _loc5_ = Point.distance(param1,_loc4_);
            _loc6_ = _loc5_ / (param2 * LayerManager.stage.frameRate);
            this._callback = param3;
            this._pathVector = PathFinder.instance.getCutPoints(_loc4_,param1,_loc6_);
            EnterFrameManager.instance.registerFun(this.onCustomEnterFrame);
         }
         else if(param3 != null)
         {
            param3.apply();
         }
      }
      
      private function onCustomEnterFrame() : void
      {
         if(this._pathVector == null)
         {
            EnterFrameManager.instance.removeFun(this.onCustomEnterFrame);
            return;
         }
         var _loc1_:Point = this._pathVector.shift();
         var _loc2_:Rectangle = this._scene.scrollRect;
         _loc2_.x = _loc1_.x;
         _loc2_.y = _loc1_.y;
         this._scene.scrollRect = _loc2_;
         if(this._pathVector.length == 0)
         {
            this._pathVector = null;
            EnterFrameManager.instance.removeFun(this.onCustomEnterFrame);
            if(this._callback != null)
            {
               this._callback.apply();
            }
         }
      }
      
      private function getMyPlayerTargetPoint() : Point
      {
         var _loc1_:PlayerBase = PlayerManager.getInstance().myPlayer;
         var _loc2_:Point = new Point(_loc1_.x - LoaderContainer.stageWidth / 2,_loc1_.y - LoaderContainer.stageHeight / 2);
         if(_loc2_.x < 0)
         {
            _loc2_.x = 0;
         }
         if(_loc2_.y < 0)
         {
            _loc2_.y = 0;
         }
         return _loc2_;
      }
   }
}

