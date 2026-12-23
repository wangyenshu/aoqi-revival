package mmo.interfaces
{
   import flash.events.Event;
   
   public class InitServiceEvent extends Event
   {
      
      public static const onInited:* = "onInited";
      
      public var params:Object;
      
      public function InitServiceEvent(param1:String, param2:Object)
      {
         super(param1);
         this.params = param2;
      }
      
      override public function toString() : String
      {
         return formatToString("InitServiceEvent","type","bubbles","cancelable","eventPhase","params");
      }
      
      override public function clone() : Event
      {
         return new InitServiceEvent(this.type,this.params);
      }
   }
}

