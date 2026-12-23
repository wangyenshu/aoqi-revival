// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.log
{
   internal class Log2Native implements Loggable
   {
      
      public function Log2Native()
      {
         super();
      }
      
      public function print(param1:String, param2:String, param3:Array) : void
      {
         var _loc4_:String = param3.join("").replace(/\\/g,"\\\\").replace(/"/g,"\\\"").replace(/\r\n/g,"Г").replace(/\n/g,"Г");
      }
   }
}

