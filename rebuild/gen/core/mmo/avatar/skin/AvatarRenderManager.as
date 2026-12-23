// LATER: decompiled from the live material_avatarservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.avatar.skin
{
   import flash.events.Event;
   import mmo.common.event.EnterFrameManager;
   import mmo.loader.LoaderContainer;
   import mmo.play.scene.SceneManager;
   
   public class AvatarRenderManager
   {
      
      public static const instance:AvatarRenderManager = new AvatarRenderManager();
      
      private var renderFunList:Vector.<Function> = new Vector.<Function>();
      
      public function AvatarRenderManager()
      {
         super();
      }
      
      public function init() : void
      {
         EnterFrameManager.instance.registerFun(this.onEnterFrame,null,1);
         LoaderContainer.instance.addEventListener(Event.RENDER,this.onRender);
      }
      
      public function register(param1:Function) : void
      {
         var _loc2_:* = this.renderFunList.indexOf(param1);
         if(_loc2_ == -1)
         {
            this.renderFunList.push(param1);
         }
      }
      
      public function remove(param1:Function) : void
      {
         var _loc2_:* = this.renderFunList.indexOf(param1);
         if(_loc2_ == -1)
         {
            return;
         }
         this.renderFunList.splice(_loc2_,1);
      }
      
      private function onEnterFrame() : void
      {
         LoaderContainer.instance.stage.invalidate();
      }
      
      private function onRender(param1:Event) : void
      {
         if(this.renderFunList.length == 0)
         {
            return;
         }
         if(SceneManager.getInstance().isSuspend)
         {
            return;
         }
         var _loc2_:int = int(this.renderFunList.length);
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            this.renderFunList[_loc3_].apply();
            _loc3_++;
         }
      }
   }
}

