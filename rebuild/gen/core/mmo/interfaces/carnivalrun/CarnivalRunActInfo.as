// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.carnivalrun
{
   public class CarnivalRunActInfo
   {
      
      private var _id:int;
      
      private var _name:String;
      
      private var _startTime:String;
      
      private var _endTime:String;
      
      private var _tips:String;
      
      private var _link:String;
      
      private var _linkH5:String;
      
      private var _noticeId:int;
      
      public function CarnivalRunActInfo(param1:int, param2:String, param3:String, param4:String, param5:String, param6:String, param7:String, param8:int)
      {
         super();
         this._id = param1;
         this._name = param2;
         this._startTime = param3;
         this._endTime = param4;
         this._tips = param5;
         this._link = param6;
         this._linkH5 = param7;
         this._noticeId = param8;
      }
      
      public function get id() : int
      {
         return this._id;
      }
      
      public function get name() : String
      {
         return this._name;
      }
      
      public function get startTime() : String
      {
         return this._startTime;
      }
      
      public function get endTime() : String
      {
         return this._endTime;
      }
      
      public function get tips() : String
      {
         return this._tips;
      }
      
      public function get link() : String
      {
         return this._link;
      }
      
      public function get noticeId() : int
      {
         return this._noticeId;
      }
   }
}

