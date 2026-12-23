// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.scene.scrollstrategy
{
   import flash.display.DisplayObject;
   import flash.geom.Rectangle;
   import mmo.config.ConfigReader;
   import mmo.loader.LoaderContainer;
   import mmo.play.scene.AbstractScene;
   import mmo.play.scene.SceneManager;
   
   public class BaseScrollStrategy implements IScrollStrategy
   {
      
      protected var srcollFactorHor:Number = 0.5;
      
      protected var srcollFactorVer:Number = 0.3;
      
      protected var _lastFocObjX:Number;
      
      protected var _lastFocObjY:Number;
      
      protected var _absScene:AbstractScene;
      
      protected var _focusedObject:DisplayObject;
      
      public function BaseScrollStrategy()
      {
         super();
      }
      
      public function register(param1:AbstractScene, param2:DisplayObject) : void
      {
         var _loc3_:Object = ConfigReader.instance.getBigScene(SceneManager.getInstance().loadedSceneInfo.sceneName);
         this.srcollFactorHor = _loc3_.sfh;
         this.srcollFactorVer = _loc3_.sfv;
         this._absScene = param1;
         this._focusedObject = param2;
      }
      
      public function activeStrategy() : void
      {
         throw new Error("activeStrategy方法未由子类重写");
      }
      
      public function dispose() : void
      {
         throw new Error("dispose方法未由子类重写");
      }
      
      public function setFocusedObject(param1:DisplayObject) : void
      {
         this._focusedObject = param1;
         if(this._focusedObject != null)
         {
            this._lastFocObjX = this._focusedObject.x;
            this._lastFocObjY = this._focusedObject.y;
            this.initSceneScrollRect();
         }
      }
      
      protected function initSceneScrollRect() : void
      {
         var _loc1_:Rectangle = new Rectangle(0,0,LoaderContainer.instance.stage.stageWidth,LoaderContainer.instance.stage.stageHeight);
         _loc1_.x -= LoaderContainer.instance.stage.stageWidth * 0.5 - this._focusedObject.x;
         _loc1_.y -= LoaderContainer.instance.stage.stageHeight * 0.5 - this._focusedObject.y;
         this.adjustScrollRect(_loc1_);
         this._absScene.scrollRect = _loc1_;
      }
      
      protected function adjustScrollRect(param1:Rectangle) : *
      {
         if(param1.x < 0)
         {
            param1.x = 0;
         }
         if(param1.y < 0)
         {
            param1.y = 0;
         }
         if(param1.x + param1.width > this._absScene.getSceneWidth())
         {
            param1.x = this._absScene.getSceneWidth() - param1.width;
         }
         if(param1.y + param1.height > this._absScene.getSceneHeight())
         {
            param1.y = this._absScene.getSceneHeight() - param1.height;
         }
      }
   }
}

