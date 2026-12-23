package mmo.interfaces.servicebuilder
{
   import mmo.interfaces.IDownloadInitService;
   import mmo.interfaces.IService;
   import mmo.interfaces.InitServiceEvent;
   import mmo.interfaces.SingleLocator;
   
   public class ServiceInitCommand extends ServiceBuildCommand
   {
      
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
         else
         {
            this.serviceInfo.state = ServiceInitState.inited;
            this.executed();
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

