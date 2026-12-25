package mmo.interfaces.servicebuilder
{
   import flash.utils.clearTimeout;
   import flash.utils.getQualifiedClassName;
   import flash.utils.setTimeout;
   import mmo.interfaces.IDownloadInitService;
   import mmo.interfaces.IInitService;
   import mmo.interfaces.IService;
   import mmo.interfaces.InitServiceEvent;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.SingleLocator;
   import mmo.revival.Trace;
   
   public class ServiceInitCommand extends ServiceBuildCommand
   {
      /** REVIVAL: how long a service started on first use may take to say it is ready. */
      private static const INIT_ON_GET_MS:int = 5000;

      public function ServiceInitCommand()
      {
         super();
      }
      
      override protected function executing() : void
      {
         var _loc1_:IDownloadInitService = null;
         if(this.serviceInfo.state >= ServiceInitState.inited && this.serviceInfo.locator is SingleLocator)
         {
            this.executed();
            return;
         }
         if(this.service is IDownloadInitService)
         {
            _loc1_ = IDownloadInitService(service);
            _loc1_.addEventListener(InitServiceEvent.onInited,this.onDownloadServiceInited);
            _loc1_.init();
         }
         else if(this.service is IInitService && ServiceContainer.initOnGet)
         {
            this.initOnGet(IInitService(this.service));
         }
         else
         {
            this.serviceInfo.state = ServiceInitState.inited;
            this.executed();
         }
      }

      // REVIVAL: a service that starts (IInitService) and is first asked for after the boot is
      // started here, and handed over once it says it is ready, as the live loader's container does
      // (ServiceContainer.initService): the later modules (the quest panel's TaskPanelService …)
      // make their data in init() and were handed over never started. One that does not say it is
      // ready within INIT_ON_GET_MS, or whose init() throws, is handed over all the same (told to
      // the page). The boot starts its own services itself (BootLoader).
      private function initOnGet(s:IInitService) : void
      {
         var self:ServiceInitCommand = this;
         var done:Boolean = false;
         var timer:uint = 0;
         var finish:Function = function(e:* = null):void
         {
            if(done)
            {
               return;
            }
            done = true;
            clearTimeout(timer);
            s.removeEventListener(InitServiceEvent.onInited,finish);
            self.serviceInfo.state = ServiceInitState.inited;
            self.executed();
         };
         s.addEventListener(InitServiceEvent.onInited,finish);
         ServiceContainer.startedOnGet[s] = true;
         timer = setTimeout(function():void
         {
            if(!done)
            {
               Trace.log("service " + getQualifiedClassName(s) + " started on first use did not say it was ready in " + INIT_ON_GET_MS + " ms; handed over");
               finish();
            }
         },INIT_ON_GET_MS);
         try
         {
            s.init();
         }
         catch(e:Error)
         {
            Trace.log("service " + getQualifiedClassName(s) + " started on first use: init threw " + e.message);
            finish();
         }
      }
      
      private function onDownloadServiceInited(param1:InitServiceEvent) : void
      {
         var _loc2_:IService = IService(param1.target);
         _loc2_.removeEventListener(InitServiceEvent.onInited,this.onDownloadServiceInited);
         this.serviceInfo.state = ServiceInitState.inited;
         this.executed();
      }
   }
}
