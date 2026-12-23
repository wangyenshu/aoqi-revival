package mmo.interfaces.servicebuilder
{
   import mmo.interfaces.IService;
   import mmo.interfaces.InjectObject;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.SingleLocator;
   
   public class ServiceInjectCommand extends ServiceBuildCommand
   {
      
      private var downloadServices:Array;
      
      private var injectCount:int = 0;
      
      public function ServiceInjectCommand()
      {
         super();
      }
      
      private function get curInjectObject() : InjectObject
      {
         return this.serviceInfo.injectObjects[this.injectCount] as InjectObject;
      }
      
      private function inject() : void
      {
         var _loc1_:Array = null;
         var _loc2_:String = null;
         if(this.service[this.curInjectObject.property] is Array)
         {
            _loc1_ = [];
            for each(_loc2_ in this.curInjectObject.serviceNames)
            {
               _loc1_.push(ServiceContainer.getService(_loc2_));
            }
            this.service[this.curInjectObject.property] = _loc1_;
         }
         else
         {
            this.service[this.curInjectObject.property] = ServiceContainer.getService(this.curInjectObject.serviceNames[0]);
         }
         ++this.injectCount;
      }
      
      override protected function executing() : void
      {
         if(this.serviceInfo.state >= ServiceInitState.injected && this.serviceInfo.locator is SingleLocator)
         {
            this.executed();
            return;
         }
         this.next();
      }
      
      private function next() : void
      {
         var serviceName:String = null;
         var onGetService:Function = null;
         if(this.serviceInfo.injectObjects.length == 0 || this.injectCount == this.serviceInfo.injectObjects.length)
         {
            this.serviceInfo.state = ServiceInitState.injected;
            this.executed();
            return;
         }
         this.downloadServices = [];
         for each(serviceName in this.curInjectObject.serviceNames)
         {
            onGetService = function onGetService(param1:IService, param2:Object):*
            {
               this.downloadServices.push(serviceName);
               if(this.downloadServices.length == this.curInjectObject.serviceNames.length)
               {
                  this.inject();
                  this.next();
               }
            };
            ServiceContainer.instance.tryGetService2D(serviceName,this.domain,onGetService,this);
         }
      }
   }
}

