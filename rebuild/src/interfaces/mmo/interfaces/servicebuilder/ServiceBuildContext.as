package mmo.interfaces.servicebuilder
{
   import flash.system.ApplicationDomain;
   import mmo.interfaces.IService;
   import mmo.interfaces.ServiceInfo;
   import mmo.loader.domain.ApplicationDomainGetter;
   
   public class ServiceBuildContext
   {
      
      public var tempResource:Boolean;
      
      public var serviceInfo:ServiceInfo;
      
      public var callback:Function;
      
      public var domain:ApplicationDomain;
      
      public var params:Object;
      
      public var service:IService;
      
      public var thisObject:*;
      
      public function ServiceBuildContext(param1:ServiceInfo, param2:Function, param3:*, param4:Object, param5:Boolean, param6:ApplicationDomain)
      {
         super();
         this.serviceInfo = param1;
         if(param5)
         {
            this.serviceInfo = param1.clone();
         }
         this.callback = param2;
         this.thisObject = param3;
         this.params = param4;
         this.tempResource = param5;
         if(param6 != null)
         {
            this.domain = param6;
         }
         else if(param5)
         {
            this.domain = ApplicationDomainGetter.getTempDomain();
         }
         else
         {
            this.domain = ApplicationDomain.currentDomain; // REBUILT: the 2014 loader has no getMainDomain
         }
      }
      
      public function dispose() : void
      {
         this.serviceInfo = null;
         this.service = null;
         this.callback = null;
         this.params = null;
         this.domain = null;
      }
   }
}

