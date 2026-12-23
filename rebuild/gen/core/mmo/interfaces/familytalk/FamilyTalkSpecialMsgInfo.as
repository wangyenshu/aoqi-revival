// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.familytalk
{
   public class FamilyTalkSpecialMsgInfo
   {
      
      private var _speakerName:String = "盟主玄月";
      
      private var _msg:String;
      
      private var _gotoSceneName:String;
      
      private var _gotoLocationName:String = "default";
      
      private var _onGoFunc:Function;
      
      public function FamilyTalkSpecialMsgInfo(param1:String)
      {
         super();
         this._msg = param1;
      }
      
      public function get msg() : String
      {
         return this._msg;
      }
      
      public function get gotoSceneName() : String
      {
         return this._gotoSceneName;
      }
      
      public function set gotoSceneName(param1:String) : void
      {
         this._gotoSceneName = param1;
      }
      
      public function get gotoLocationName() : String
      {
         return this._gotoLocationName;
      }
      
      public function set gotoLocationName(param1:String) : void
      {
         this._gotoLocationName = param1;
      }
      
      public function get onGoFunc() : Function
      {
         return this._onGoFunc;
      }
      
      public function set onGoFunc(param1:Function) : void
      {
         this._onGoFunc = param1;
      }
      
      public function get speakerName() : String
      {
         return this._speakerName;
      }
      
      public function set speakerName(param1:String) : void
      {
         this._speakerName = param1;
      }
   }
}

