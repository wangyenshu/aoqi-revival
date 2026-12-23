// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.log
{
   import flash.events.Event;
   import flash.events.IOErrorEvent;
   import flash.events.SecurityErrorEvent;
   import flash.net.Socket;
   
   internal class Log2Socket implements Loggable
   {
      
      private static var sSocket:Socket;
      
      private static const HOLDING_LINES_MAX_LENGTH:int = 200;
      
      private static var sSocketStandby:Boolean = false;
      
      private static var sSocketInit:Boolean = false;
      
      private static var sEnabled:Boolean = true;
      
      private static var sHoldingLines:Array = [];
      
      public function Log2Socket()
      {
         super();
      }
      
      public function print(param1:String, param2:String, param3:Array) : void
      {
         if(sEnabled)
         {
            if(!sSocketStandby)
            {
               if(sHoldingLines.length >= HOLDING_LINES_MAX_LENGTH)
               {
                  sHoldingLines = [];
                  sEnabled = false;
                  return;
               }
               sHoldingLines.push(this.format(param1,param2,param3));
               if(!sSocketInit)
               {
                  sSocketInit = true;
                  sSocket = new Socket();
                  sSocket.addEventListener(Event.CONNECT,this.onConnect);
                  sSocket.addEventListener(IOErrorEvent.IO_ERROR,this.onIOError);
                  sSocket.addEventListener(SecurityErrorEvent.SECURITY_ERROR,this.onSecurityError);
                  sSocket.connect("127.0.0.1",59999);
               }
               return;
            }
            sSocket.writeMultiByte(this.format(param1,param2,param3),"GBK");
            sSocket.flush();
         }
      }
      
      private function onConnect(param1:Event) : void
      {
         while(sHoldingLines.length > 0)
         {
            sSocket.writeMultiByte(sHoldingLines.shift(),"GBK");
         }
         sSocket.flush();
         sSocket.removeEventListener(Event.CONNECT,this.onConnect);
         sSocketStandby = true;
      }
      
      private function onIOError(param1:IOErrorEvent) : void
      {
         sHoldingLines = [];
         sEnabled = false;
      }
      
      private function onSecurityError(param1:SecurityErrorEvent) : void
      {
         sHoldingLines = [];
         sEnabled = false;
      }
      
      private function format(param1:String, param2:String, param3:Array) : String
      {
         var _loc4_:String = param3.join("").replace(/\\/g,"\\\\").replace(/"/g,"\\\"").replace(/\r\n/g,"Г").replace(/\n/g,"Г");
         return "log{\"type\":\"" + param1 + "\",\"tag\":\"" + param2 + "\",\"msg\":\"" + _loc4_ + "\"}\r\n";
      }
   }
}

