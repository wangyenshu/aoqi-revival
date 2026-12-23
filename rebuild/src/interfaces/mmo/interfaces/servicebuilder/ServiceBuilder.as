package mmo.interfaces.servicebuilder
{
   import flash.events.EventDispatcher;
   import mmo.interfaces.IService;
   
   public class ServiceBuilder extends EventDispatcher
   {
      
      private var commands:Array = [];
      
      private var context:ServiceBuildContext;
      
      public function ServiceBuilder()
      {
         super();
      }
      
      public static function getDownloadBuilder() : ServiceBuilder
      {
         var _loc1_:ServiceBuilder = new ServiceBuilder();
         _loc1_.commands.push(ServiceRefFileCommand);
         _loc1_.commands.push(ServiceDownloadCommand);
         _loc1_.commands.push(ServiceCreateCommand);
         _loc1_.commands.push(ServiceInjectCommand);
         _loc1_.commands.push(ServiceInitCommand);
         return _loc1_;
      }
      
      public static function getNormalBuilder() : ServiceBuilder
      {
         var _loc1_:ServiceBuilder = new ServiceBuilder();
         _loc1_.commands.push(ServiceCreateCommand);
         _loc1_.commands.push(ServiceInjectCommand);
         return _loc1_;
      }
      
      private function onAllExecuted(param1:Boolean) : void
      {
         var success:Boolean = param1;
         if(success)
         {
            try
            {
               this.context.service["params"] = this.context.params;
            }
            catch(e:Error)
            {
            }
         }
         this.context.callback.apply(this.context.thisObject);
      }
      
      public function dispose() : void
      {
         this.commands = null;
         this.context.dispose();
         this.context = null;
      }
      
      private function nextCommand() : void
      {
         if(this.commands.length == 0)
         {
            this.onAllExecuted(true);
            return;
         }
         var _loc1_:Class = this.commands.shift() as Class;
         var _loc2_:ServiceBuildCommand = ServiceBuildCommand(new _loc1_());
         _loc2_.execute(this.context,this.onSubCommandExecuted,this);
      }
      
      private function onSubCommandExecuted(param1:Boolean) : void
      {
         if(param1)
         {
            this.nextCommand();
         }
         else
         {
            this.onAllExecuted(false);
         }
      }
      
      public function build(param1:ServiceBuildContext) : IService
      {
         this.context = param1;
         this.nextCommand();
         if(this.context == null)
         {
            return null;
         }
         return this.context.service;
      }
   }
}

