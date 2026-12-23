package mmo.interfaces.servicebuilder
{
   import flash.events.EventDispatcher;
   import flash.system.ApplicationDomain;
   import mmo.interfaces.IService;
   import mmo.interfaces.ServiceInfo;
   
   internal class ServiceBuildCommand extends EventDispatcher
   {
      
      private var thisObj:*;
      
      private var callback:Function;
      
      protected var context:ServiceBuildContext;
      
      public function ServiceBuildCommand()
      {
         super();
      }
      
      final protected function get serviceInfo() : ServiceInfo
      {
         return this.context.serviceInfo;
      }
      
      final protected function get domain() : ApplicationDomain
      {
         return this.context.domain;
      }
      
      final protected function executed(param1:Boolean = true) : void
      {
         this.callback.apply(this.thisObj,[param1]);
         this.context = null;
         this.callback = null;
         this.thisObj = null;
      }
      
      final protected function set service(param1:IService) : void
      {
         this.context.service = param1;
      }
      
      protected function executing() : void
      {
      }
      
      final protected function get service() : IService
      {
         return this.context.service;
      }
      
      final public function execute(param1:ServiceBuildContext, param2:Function, param3:*) : void
      {
         this.context = param1;
         this.callback = param2;
         this.thisObj = param3;
         this.executing();
      }
   }
}

