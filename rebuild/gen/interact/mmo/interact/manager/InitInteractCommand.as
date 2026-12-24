// LATER: decompiled from the live interact/interactservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.interact.manager
{
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.interact.IInteractService;
   import mmo.interfaces.interact.InteractEvent;
   import mmo.loader.loadingsprite.ILoadingSprite;
   import mmo.util.command.ISceneCommand;
   import mmo.util.command.SceneSimpleCommand;
   
   public class InitInteractCommand extends SceneSimpleCommand implements ISceneCommand
   {
      
      private var _content:Object;
      
      public function InitInteractCommand()
      {
         super();
      }
      
      override public function execute(param1:Object) : void
      {
         this._content = param1;
         this.initInterat();
      }
      
      private function initInterat() : void
      {
         var _loc1_:IInteractService = IInteractService(ServiceContainer.getService(IInteractService));
         var _loc2_:ILoadingSprite = this._content["loadingSprite"];
         _loc1_.initInteract(_loc2_);
         succeed(this._content);
         this._content = null;
      }
      
      private function onAllInteractsInited(param1:InteractEvent) : *
      {
         var _loc2_:IInteractService = IInteractService(param1.target);
         _loc2_.removeEventListener(InteractEvent.ALL_INTERACT_INITED,this.onAllInteractsInited);
         succeed(this._content);
         this._content = null;
      }
   }
}

