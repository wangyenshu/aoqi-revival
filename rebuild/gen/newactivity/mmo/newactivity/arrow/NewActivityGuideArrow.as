// LATER: decompiled from the live newactivity/newactivityservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.newactivity.arrow
{
   import flash.display.Sprite;
   import mmo.interfaces.scene.SceneNames;
   import mmo.loader.scheduler.ResScheduler;
   import mmo.play.scene.SceneManager;
   import mmo.play.scene.SceneManagerEvent;
   
   public class NewActivityGuideArrow
   {
      
      private static var _instance:NewActivityGuideArrow;
      
      private var _arrow:Sprite;
      
      private var _arrowInfo:NewActivityArrowInfo;
      
      private var _url:String;
      
      private var _clsArrow:String;
      
      public function NewActivityGuideArrow()
      {
         super();
      }
      
      public static function get instance() : NewActivityGuideArrow
      {
         if(_instance == null)
         {
            _instance = new NewActivityGuideArrow();
         }
         return _instance;
      }
      
      public function checkAddArrow(param1:NewActivityArrowInfo, param2:String = "interact/arrow_res", param3:String = "mmo.interacthelper.arrow.Arrow_res") : void
      {
         SceneManager.getInstance().addEventListener(SceneManagerEvent.UNLOAD_SCENE,this.onUnloadScene);
         this._arrowInfo = param1;
         this._url = param2;
         this._clsArrow = param3;
         if(this._arrowInfo == null)
         {
            return;
         }
         if(this._arrowInfo.sceneName == SceneNames.FARM)
         {
            if(SceneManager.getInstance().loadedSceneInfo.inMyFarm)
            {
               this.addArrow();
            }
            else
            {
               SceneManager.getInstance().addEventListener(SceneManagerEvent.SCENE_INITED,this.onSceneInited);
            }
         }
         else if(this._arrowInfo.sceneName == "otherFarm")
         {
            if(Boolean(SceneManager.getInstance().loadedSceneInfo.inFarm) && !SceneManager.getInstance().loadedSceneInfo.inMyFarm)
            {
               this.addArrow();
            }
            else
            {
               SceneManager.getInstance().addEventListener(SceneManagerEvent.SCENE_INITED,this.onSceneInited);
            }
         }
         else if(SceneManager.getInstance().loadedSceneInfo.sceneName == this._arrowInfo.sceneName)
         {
            this.addArrow();
         }
         else
         {
            SceneManager.getInstance().addEventListener(SceneManagerEvent.SCENE_INITED,this.onSceneInited);
         }
      }
      
      public function removeArrow() : void
      {
         var _loc1_:String = null;
         if(this._arrow != null && this._arrow.parent != null)
         {
            _loc1_ = this._arrowInfo.layer;
            switch(_loc1_)
            {
               case "background":
                  SceneManager.getInstance().loadedSceneInfo.scene.backGround.removeChild(this._arrow);
                  break;
               case "container":
                  SceneManager.getInstance().loadedSceneInfo.scene.container.removeChild(this._arrow);
                  break;
               default:
                  SceneManager.getInstance().loadedSceneInfo.scene.foreGround.removeChild(this._arrow);
            }
         }
      }
      
      private function onUnloadScene(param1:SceneManagerEvent) : void
      {
         SceneManager.getInstance().removeEventListener(SceneManagerEvent.UNLOAD_SCENE,this.onUnloadScene);
         this.removeArrow();
      }
      
      private function onSceneInited(param1:SceneManagerEvent) : void
      {
         this.checkAddArrow(this._arrowInfo,this._url,this._clsArrow);
         SceneManager.getInstance().removeEventListener(SceneManagerEvent.SCENE_INITED,this.onSceneInited);
      }
      
      private function addArrow() : void
      {
         this._arrow = this.getArrowRes();
         if(this._arrow == null)
         {
            ResScheduler.getResource(this._url,this.onGetRes,this._clsArrow);
         }
         else
         {
            this.onGetRes(this._arrow);
         }
      }
      
      private function onGetRes(param1:Sprite) : void
      {
         this._arrow = param1;
         this._arrow.mouseEnabled = false;
         this._arrow.mouseChildren = false;
         this._arrow.x = this._arrowInfo.pt.x;
         this._arrow.y = this._arrowInfo.pt.y + 1;
         this._arrow.rotation = this._arrowInfo.rotation;
         this._arrow.name = "interacthelper_arrow";
         var _loc2_:String = this._arrowInfo.layer;
         var _loc3_:String = SceneManager.getInstance().loadedSceneInfo.sceneName;
         SceneManager.getInstance().loadedSceneInfo.scene.foreGround.addChild(this._arrow);
      }
      
      private function getArrowRes() : Sprite
      {
         var _loc1_:Sprite = SceneManager.getInstance().loadedSceneInfo.scene.foreGround;
         return _loc1_.getChildByName("interacthelper_arrow") as Sprite;
      }
   }
}

