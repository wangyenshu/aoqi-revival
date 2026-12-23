package mmo.interfaces
{
   import flash.system.ApplicationDomain;
   
   public class DefaultLocator implements IServiceLocator
   {
      
      private var domain:ApplicationDomain;
      
      private var serviceInfo:ServiceInfo;
      
      public function DefaultLocator(param1:ServiceInfo, param2:ApplicationDomain)
      {
         super();
         this.serviceInfo = param1;
         this.domain = param2;
      }
      
      public function getInstance() : IService
      {
         var _loc1_:Class = null;
         _loc1_ = this.domain.getDefinition(this.serviceInfo.serviceType) as Class;
         var _loc2_:Object = new _loc1_();
         if(!(_loc2_ is IService))
         {
            throw new Error(this.serviceInfo.serviceType + "不是IService的实现类！");
         }
         this.domain = null;
         return IService(_loc2_);
      }
   }
}

