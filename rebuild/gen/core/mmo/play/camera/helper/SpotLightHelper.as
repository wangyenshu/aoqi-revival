// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.camera.helper
{
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import mmo.loader.LoaderContainer;
   import mmo.loader.layer.LayerManager;
   import mmo.play.scene.SceneBase;
   import mmo.play.scene.SceneManager;
   
   public class SpotLightHelper
   {
      
      private static var _instance:SpotLightHelper;
      
      private var _isSpoting:Boolean;
      
      private var _container:Sprite;
      
      private var _scene:SceneBase;
      
      public function SpotLightHelper()
      {
         super();
      }
      
      public static function get instance() : SpotLightHelper
      {
         if(_instance == null)
         {
            _instance = new SpotLightHelper();
         }
         return _instance;
      }
      
      public function setSpotLight(param1:DisplayObject, param2:Number) : void
      {
         if(SceneManager.getInstance().isLoading || this._isSpoting)
         {
            return;
         }
         this._scene = SceneManager.getInstance().loadedSceneInfo.scene;
         this._isSpoting = true;
         var _loc3_:Point = this._scene.scenePointToStage(new Point(param1.x,param1.y));
         var _loc4_:Rectangle = param1.getBounds(param1);
         var _loc5_:Number = _loc3_.x + _loc4_.x + _loc4_.width / 2;
         var _loc6_:Number = _loc3_.y + _loc4_.y + _loc4_.height / 2;
         var _loc7_:Number = Math.max(_loc4_.width / 2,_loc4_.height / 2);
         var _loc8_:Sprite = new Sprite();
         _loc8_.graphics.beginFill(0);
         _loc8_.graphics.drawRect(0,0,LoaderContainer.stageWidth,LoaderContainer.stageHeight);
         _loc8_.graphics.endFill();
         _loc8_.graphics.beginFill(1);
         _loc8_.graphics.drawCircle(_loc5_,_loc6_,_loc7_ * param2);
         _loc8_.graphics.endFill();
         var _loc9_:BitmapData = new BitmapData(LoaderContainer.stageWidth,LoaderContainer.stageHeight,true);
         _loc9_.draw(_loc8_);
         _loc9_.floodFill(_loc5_,_loc6_,0);
         _loc9_.floodFill(_loc5_ - _loc7_,_loc6_ - _loc7_,2130706432);
         var _loc10_:Bitmap = new Bitmap(_loc9_);
         this._container = new Sprite();
         this._container.addChild(_loc10_);
         LayerManager.getBaseTop().addChild(this._container);
      }
      
      public function clearSpotLight() : void
      {
         if(this._isSpoting)
         {
            if(Boolean(this._container) && Boolean(LayerManager.getBaseTop().contains(this._container)))
            {
               LayerManager.getBaseTop().removeChild(this._container);
            }
         }
         this._isSpoting = false;
      }
   }
}

