// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.scene.command.loadscene
{
   import flash.display.DisplayObject;
   import mmo.common.dialog.NewDialog;
   import mmo.config.ConfigReader;
   import mmo.loader.CustomLoader;
   import mmo.loader.CustomLoaderEvent;
   import mmo.loader.LoadingSpriteType;
   import mmo.loader.loadingsprite.ILoadingSprite;
   import mmo.loader.scheduler.ResPriority;
   import mmo.loader.scheduler.ResScheduler;
   import mmo.play.scene.SceneInfo;
   import mmo.util.command.ISceneCommand;
   import mmo.util.command.SceneSimpleCommand;
   
   public class DownloadSceneCommand extends SceneSimpleCommand implements ISceneCommand
   {
      
      protected var _content:Object;
      
      public function DownloadSceneCommand()
      {
         super();
      }
      
      override public function execute(param1:Object) : void
      {
         this._content = param1;
         var _loc2_:SceneInfo = param1["SceneInfo"] as SceneInfo;
         var _loc3_:String = ConfigReader.instance.getLoadingSprite(_loc2_.sceneName);
         if(_loc3_ == null || _loc3_ == "")
         {
            this.getSceneDesc(_loc2_.sceneName);
         }
         else
         {
            this.getLoadingSprite(_loc3_);
         }
      }
      
      protected function getLoadingSprite(param1:String) : void
      {
         var _loc2_:String = "mmo." + param1 + ".LoadSprite";
         ResScheduler.getResource("loadsprite/" + param1,this.onGetLoadingSprite,_loc2_);
      }
      
      private function onGetLoadingSprite(param1:DisplayObject) : void
      {
         this._content["loadingSprite"] = param1;
         var _loc2_:SceneInfo = this._content["SceneInfo"] as SceneInfo;
         this.getSceneDesc(_loc2_.sceneName);
      }
      
      protected function getSceneDesc(param1:String) : void
      {
         var _loc2_:String = ConfigReader.instance.getSceneDescription(param1);
         var _loc3_:SceneInfo = this._content["SceneInfo"] as SceneInfo;
         _loc3_.sceneDesc = _loc2_;
         this.onGetSceneDesc("正在进入" + _loc2_ + "……");
      }
      
      protected function onGetSceneDesc(param1:String) : void
      {
         var _loc2_:SceneInfo = this._content["SceneInfo"] as SceneInfo;
         var _loc3_:CustomLoader = new CustomLoader(ResPriority.HIGHEST,true,_loc2_.applicationDomain);
         _loc3_.addEventListener(CustomLoaderEvent.onLoadCompleted,this.onLoadScene);
         _loc3_.addEventListener(CustomLoaderEvent.onError,this.onLoadError);
         this._content["Loader"] = _loc3_;
         var _loc4_:ILoadingSprite = this._content["loadingSprite"] as ILoadingSprite;
         if(_loc4_ == null)
         {
            _loc3_.load([_loc2_.sceneSwf],LoadingSpriteType.fullScreen,false,param1);
         }
         else
         {
            _loc3_.LoadC([_loc2_.sceneSwf],_loc4_,false,param1);
         }
      }
      
      private function onLoadError(param1:CustomLoaderEvent) : void
      {
         var _loc2_:CustomLoader = param1.target as CustomLoader;
         _loc2_.removeEventListener(CustomLoaderEvent.onLoadCompleted,this.onLoadScene);
         _loc2_.removeEventListener(CustomLoaderEvent.onError,this.onLoadError);
         NewDialog.showFailMessage("加载失败，请重试。");
         _loc2_.close();
         fail(this._content);
         this._content = null;
      }
      
      private function onLoadScene(param1:CustomLoaderEvent) : void
      {
         var _loc2_:CustomLoader = param1.target as CustomLoader;
         _loc2_.removeEventListener(CustomLoaderEvent.onLoadCompleted,this.onLoadScene);
         _loc2_.removeEventListener(CustomLoaderEvent.onError,this.onLoadError);
         this._content["LoaderContent"] = param1.content;
         succeed(this._content);
         this._content = null;
      }
   }
}

