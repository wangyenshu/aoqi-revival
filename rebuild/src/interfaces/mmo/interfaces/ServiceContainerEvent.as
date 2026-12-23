package mmo.interfaces
{
   import flash.events.Event;
   
   public class ServiceContainerEvent extends Event
   {
      
      public static const onGetService:* = "onGetService";
      
      public var serviceName:String;
      
      public var service:IService;
      
      public var params:Object;
      
      public function ServiceContainerEvent(param1:String, param2:String, param3:IService, param4:Object)
      {
         super(param1);
         this.params = param4;
         this.serviceName = param2;
         this.service = param3;
      }
      
      override public function toString() : String
      {
         return formatToString("ServiceContainerEvent","type","bubbles","cancelable","eventPhase","params");
      }
      
      override public function clone() : Event
      {
         return new ServiceContainerEvent(this.type,this.serviceName,this.service,this.params);
      }
   }
}

