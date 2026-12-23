package mmo.interfaces.servicebuilder
{
   import mmo.interfaces.DefaultLocator;
   import mmo.interfaces.IService;
   import mmo.interfaces.IServiceLocator;
   import mmo.interfaces.ServiceInfo;
   import mmo.interfaces.SingleLocator;
   
   public class ServiceCreateCommand extends ServiceBuildCommand
   {
      
      public function ServiceCreateCommand()
      {
         super();
      }
      
      private function getLocator(param1:ServiceInfo) : IServiceLocator
      {
         var _loc3_:IServiceLocator = null;
         var _loc4_:Class = null;
         if(param1.locator != null)
         {
            return param1.locator;
         }
         var _loc2_:String = param1.locatorType;
         switch(_loc2_)
         {
            case "mmo.interfaces.DefaultLocator":
               return new DefaultLocator(param1,this.domain);
            case "mmo.interfaces.SingleLocator":
               _loc3_ = new SingleLocator(param1);
               param1.locator = _loc3_;
               return _loc3_;
            default:
               _loc4_ = this.domain.getDefinition(param1.locatorType) as Class;
               _loc3_ = IServiceLocator(new _loc4_());
               param1.locator = _loc3_;
               return _loc3_;
         }
      }
      
      internal function createService(param1:ServiceInfo) : IService
      {
         var _loc2_:IServiceLocator = this.getLocator(param1);
         return _loc2_.getInstance();
      }
      
      override protected function executing() : void
      {
         if(this.serviceInfo.state >= ServiceInitState.created)
         {
            this.service = this.createService(serviceInfo);
            this.executed();
            return;
         }
         this.service = this.createService(serviceInfo);
         if(this.service != null)
         {
            serviceInfo.state = ServiceInitState.created;
            this.executed();
         }
         else
         {
            this.executed(false);
         }
      }
   }
}

