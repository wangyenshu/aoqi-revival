package mmo.interfaces.servicebuilder
{
   import flash.events.Event;
   import mmo.loader.scheduler.ResPriority;
   import mmo.loader.scheduler.ResScheduler;
   
   public class ServiceDownloadCommand extends ServiceBuildCommand
   {
      
      public function ServiceDownloadCommand()
      {
         super();
      }
      
      private function onLoadServiceError(param1:Event) : void
      {
         this.serviceInfo.state = ServiceInitState.none;
         this.executed(false);
      }
      
      private function onLoadedService(param1:*) : void
      {
         this.serviceInfo.state = ServiceInitState.download;
         this.executed();
      }
      
      override protected function executing() : void
      {
         // REVIVAL: a stand-in of a later service (tools/gen_standins.py) has no module: its
         // class is in library/interfaces.
         if(this.serviceInfo.state >= ServiceInitState.download || !this.serviceInfo.swf)
         {
            this.executed();
            return;
         }
         this.loadServiceSwf();
      }
      
      private function loadServiceSwf() : void
      {
         ResScheduler.getResource(serviceInfo.swf,this.onLoadedService,"",this.onLoadServiceError,null,ResPriority.HIGHEST,false,this.domain);
      }
   }
}

