// REBUILT: the 2014 control bar service (controlbar/controlbar.swf of 2014 is lost). The bar,
// the place plate and the side icons are drawn from the one 2014 picture of them (Hud2014);
// IControlBarService is the live one (the live code standing in for lost 2014 code calls it):
// what the 2014 bar had is done, the rest (the live side bar, its pop-up icons) does nothing.
package mmo.controlbar
{
   import flash.display.Sprite;
   import flash.events.EventDispatcher;
   import mmo.interfaces.InitServiceEvent;
   import mmo.interfaces.controlbar.IControlBarService;
   import mmo.interfaces.scenetalk.ISceneTalkService;
   import mmo.loader.layer.LayerManager;
   import mmo.play.scene.SceneManager;
   import mmo.play.scene.SceneManagerEvent;

   public class ControlBarService extends EventDispatcher implements IControlBarService
   {
      private var bar:ControlBar2014;
      private var plate:PlacePlate;
      private var side:SideIcons;
      private var baixing:Sprite = new Sprite();

      public function ControlBarService()
      {
         super();
      }

      public function init() : void
      {
         try
         {
            this.bar = new ControlBar2014();
            this.plate = new PlacePlate();
            this.side = new SideIcons();
            this.showControlBar();
            this.showIconBar();
            SceneManager.getInstance().addEventListener(SceneManagerEvent.SCENE_RENDER, this.onScene);
            // The 2014 talk service shows what is said over the players once it is on.
            Calls.svc(ISceneTalkService, function(s:ISceneTalkService):void
            {
               s.activate();
            }, "talk");
            Calls.log("the 2014 control bar is up");
         }
         catch(e:Error)
         {
            Calls.log("the control bar: " + e.message + "\n" + e.getStackTrace());
         }
         dispatchEvent(new InitServiceEvent(InitServiceEvent.onInited, {}));
      }

      private function onScene(e:SceneManagerEvent) : void
      {
         try
         {
            this.plate.place = SceneManager.getInstance().loadedSceneInfo.sceneDesc;
         }
         catch(err:Error)
         {
         }
      }

      public function showControlBar() : void
      {
         LayerManager.getBaseControl().addChild(this.bar);
         LayerManager.getBaseControl().addChild(this.side);
      }

      public function hideControlBar() : void
      {
         if(this.bar.parent != null)
         {
            this.bar.parent.removeChild(this.bar);
         }
         if(this.side.parent != null)
         {
            this.side.parent.removeChild(this.side);
         }
         this.bar.hideChatLog();
      }

      public function lightIcon(param1:String, param2:Boolean = true) : void
      {
         this.bar.light(param1, param2);
      }

      public function getQiQiContainer() : Sprite
      {
         return this.bar.qiqiContainer;
      }

      public function showIconBar() : void
      {
         LayerManager.getBaseControl().addChild(this.plate);
      }

      public function hideIconBar() : void
      {
         if(this.plate.parent != null)
         {
            this.plate.parent.removeChild(this.plate);
         }
      }

      public function setIconBarPlaceName(param1:String) : void
      {
         this.plate.place = param1;
      }

      // The live side bar (later years): none in 2014.
      public function addSideBar() : void
      {
      }

      public function removeSideBar() : void
      {
      }

      public function showSideBar() : void
      {
      }

      public function hideSideBar() : void
      {
      }

      public function getControBar() : Sprite
      {
         return this.bar;
      }

      public function showHonormedalPanel() : void
      {
      }

      public function updateBarState() : void
      {
      }

      public function showAcivityIcons() : void
      {
      }

      public function hideAcivityIcons() : void
      {
      }

      public function showPopupIcons(param1:int) : void
      {
      }

      public function hidePopupIcons(param1:int) : void
      {
      }

      public function showChatPanel(param1:String = "") : void
      {
         this.bar.showChatLog();
         if(param1 != "")
         {
            this.bar.setInput(param1);
         }
      }

      public function closeChatPanel() : void
      {
         this.bar.hideChatLog();
      }

      public function get baixingContainer() : Sprite
      {
         return this.baixing;
      }
   }
}
