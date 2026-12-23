// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.notify
{
   public class OfflineMessage
   {
      
      public var msgType:int;
      
      public var sender:String;
      
      public var content:String;
      
      public var msgDate:String;
      
      public var msgId:int;
      
      public var originParams:Object;
      
      public function OfflineMessage(param1:int, param2:String, param3:String, param4:String, param5:int)
      {
         super();
         this.msgType = param1;
         this.sender = param2;
         this.content = param3;
         this.msgDate = param4;
         this.msgId = param5;
      }
   }
}

