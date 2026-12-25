// REBUILT: IJewelService for 宝石探险 of 宝石山. The live module (jewel/service/jewelservice, 2022)
// is loaded as a library, and its controller (mmo.jewel.service.controller.JewelServiceController,
// with the game's model, main panel, levels, exchange, achievements and the friends' ranking of
// December 2014) is started and asked for the main panel and the introduction; the live service's
// own showMainPanel only shows a notice of a later year that 宝石探险 was taken down.
package mmo.jewel2014
{
   import flash.events.EventDispatcher;
   import flash.system.ApplicationDomain;
   import mmo.common.ProgressFullSprite;
   import mmo.interfaces.jewel.IJewelService;
   import mmo.loader.scheduler.ResScheduler;
   import mmo.revival.Trace;

   public class JewelService2014 extends EventDispatcher implements IJewelService
   {
      private static const LIVE_MODULE:String = "jewel/service/jewelservice";

      private static const CONTROLLER:String = "mmo.jewel.service.controller.JewelServiceController";

      private var _controller:Object;

      private var _waiting:Array = [];

      private var _loading:Boolean = false;

      public function JewelService2014()
      {
         super();
      }

      public function showMainPanel() : void
      {
         this.withController(function(c:Object):void
         {
            c.showMainPanel();
         });
      }

      public function showIntroPanel() : void
      {
         this.withController(function(c:Object):void
         {
            c.showIntro();
         });
      }

      private function withController(f:Function) : void
      {
         if(this._controller != null)
         {
            f(this._controller);
            return;
         }
         this._waiting.push(f);
         if(this._loading)
         {
            return;
         }
         this._loading = true;
         ProgressFullSprite.show();
         var self:JewelService2014 = this;
         ResScheduler.getResource(LIVE_MODULE, function(content:*):void
         {
            ProgressFullSprite.close();
            try
            {
               var cls:Class = ApplicationDomain.currentDomain.getDefinition(CONTROLLER) as Class;
               self._controller = new cls();
               self._controller.init();
            }
            catch(e:Error)
            {
               Trace.log("宝石探险: the live controller: " + e.message);
               self._loading = false;
               return;
            }
            var list:Array = self._waiting;
            self._waiting = [];
            for each(var g:Function in list)
            {
               g(self._controller);
            }
         }, "", function(e:*):void
         {
            ProgressFullSprite.close();
            self._loading = false;
            Trace.log("宝石探险: " + LIVE_MODULE + " could not be loaded");
         }, null, 6, false, ApplicationDomain.currentDomain);
      }
   }
}
