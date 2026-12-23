// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.interacthelper
{
   public class InteractTime
   {
      
      private var _dayIndexs:Array;
      
      private var _startTime_hhmmss:String;
      
      private var _endTime_hhmmss:String;
      
      private var _callback:Function;
      
      public function InteractTime(param1:String, param2:String, param3:Array = null, param4:Function = null)
      {
         super();
         if(param3 == null)
         {
            this._dayIndexs = [0,1,2,3,4,5,6];
         }
         else
         {
            this._dayIndexs = param3;
         }
         this._startTime_hhmmss = param1;
         this._endTime_hhmmss = param2;
         this._callback = param4;
      }
      
      public function get dayIndexs() : Array
      {
         return this._dayIndexs;
      }
      
      public function get startTime_hhmmss() : String
      {
         return this._startTime_hhmmss;
      }
      
      public function get endTime_hhmmss() : String
      {
         return this._endTime_hhmmss;
      }
      
      public function get callback() : Function
      {
         return this._callback;
      }
   }
}

