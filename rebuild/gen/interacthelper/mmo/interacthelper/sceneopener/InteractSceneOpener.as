// LATER: decompiled from the live interact/interacthelper (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.interacthelper.sceneopener
{
   import flash.display.DisplayObject;
   import flash.display.InteractiveObject;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.system.ApplicationDomain;
   import mmo.common.utils.tips.TipsManager;
   import mmo.interfaces.interacthelper.SceneOpenerInfo;
   import mmo.loader.scheduler.ResScheduler;
   import mmo.play.scene.SceneManager;
   
   public class InteractSceneOpener
   {
      
      private static const OpenerContainerName:String = "spOpenerContainer";
      
      private var _onClickFunc:Function;
      
      private var _onGetResFunc:Function;
      
      private var _etInfo:SceneOpenerInfo;
      
      private var _et:Sprite;
      
      private var spContainer:Sprite;
      
      public function InteractSceneOpener()
      {
         super();
      }
      
      public function checkAddEt(param1:Object, param2:Function, param3:Function) : Sprite
      {
         if(param1 is SceneOpenerInfo)
         {
            this._etInfo = param1 as SceneOpenerInfo;
         }
         else
         {
            this._etInfo = SceneOpenerInfo.getEtInfoByObj(param1);
         }
         if(SceneManager.getInstance().loadedSceneInfo == null)
         {
            return null;
         }
         if(param1.sceneName != SceneManager.getInstance().loadedSceneInfo.sceneName)
         {
            return null;
         }
         this._onClickFunc = param2;
         this._onGetResFunc = param3;
         var _loc4_:Sprite = Sprite(SceneManager.getInstance().loadedSceneInfo.scene[param1.layer]).getChildByName(param1.name) as Sprite;
         if(_loc4_ != null)
         {
            _loc4_.buttonMode = true;
            if(param1.tips)
            {
               TipsManager.getInstance().addTips(_loc4_,param1.tips);
            }
            _loc4_.addEventListener(MouseEvent.CLICK,this.onClickEt);
            return _loc4_;
         }
         this._et = new Sprite();
         this._et.x = param1.pt.x;
         this._et.y = param1.pt.y;
         this._et.name = param1.name;
         this._et.buttonMode = true;
         this._et.mouseChildren = false;
         if(param1.tips)
         {
            TipsManager.getInstance().addTips(this._et,param1.tips);
         }
         this._et.addEventListener(MouseEvent.CLICK,this.onClickEt);
         SceneManager.getInstance().loadedSceneInfo.scene[param1.layer].addChild(this._et);
         this.spContainer = new Sprite();
         this.spContainer.name = "spOpenerContainer";
         this._et.addChild(this.spContainer);
         if(param1.isCurDomian)
         {
            ResScheduler.getResource(param1.resUrl,this.onGetRes,param1.cls);
         }
         else
         {
            ResScheduler.getTempResource(param1.resUrl,this.onGetRes,param1.cls);
         }
         return this._et;
      }
      
      private function onGetRes(param1:InteractiveObject, param2:ApplicationDomain = null) : *
      {
         var _loc3_:String = this._etInfo.sceneName;
         if(this._onGetResFunc != null)
         {
            this._onGetResFunc.apply(null,[param1]);
         }
         if(SceneManager.getInstance().loadedSceneInfo.sceneName == _loc3_)
         {
            if(this._et != null && this.spContainer != null)
            {
               this.spContainer.addChild(param1 as DisplayObject);
            }
         }
      }
      
      private function onClickEt(param1:MouseEvent) : void
      {
         if(this._onClickFunc != null)
         {
            this._onClickFunc.apply(null,[param1]);
         }
      }
   }
}

