package mmo.interfaces.servicebuilder
{
   import mmo.loader.scheduler.ResPriority;
   import mmo.loader.scheduler.ResScheduler;
   
   public class ServiceRefFileCommand extends ServiceBuildCommand
   {
      
      private var downloadCount:int;
      
      public function ServiceRefFileCommand()
      {
         super();
      }
      
      override protected function executing() : void
      {
         this.downloadCount = 0;
         this.next();
      }
      
      private function onGetResource(param1:*) : void
      {
         ++this.downloadCount;
         this.next();
      }
      
      private function next() : void
      {
         if(this.serviceInfo.state >= ServiceInitState.downloadRefs)
         {
            this.executed();
            return;
         }
         if(this.downloadCount == this.serviceInfo.refFiles.length)
         {
            this.serviceInfo.state = ServiceInitState.downloadRefs;
            this.executed();
            return;
         }
         var _loc1_:String = this.serviceInfo.refFiles[this.downloadCount];
         ResScheduler.getResource(_loc1_,this.onGetResource,"",null,null,ResPriority.HIGHEST,false,this.domain);
      }
   }
}

