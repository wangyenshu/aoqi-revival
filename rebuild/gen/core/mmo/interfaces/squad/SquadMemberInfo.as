// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.squad
{
   public class SquadMemberInfo
   {
      
      private var _nickName:String;
      
      private var _duoduoId:String;
      
      private var _contribution:int;
      
      private var _position:int;
      
      private var _onLine:Boolean;
      
      private var _isMember:Boolean;
      
      public function SquadMemberInfo()
      {
         super();
      }
      
      public function parse(param1:Object) : void
      {
         this._nickName = param1.nn;
         this._duoduoId = param1.dd;
         this._contribution = param1.con;
         this._position = param1.level;
         this._onLine = param1.online;
         this._isMember = param1.sapphire;
      }
      
      public function get nickName() : String
      {
         return this._nickName;
      }
      
      public function set nickName(param1:String) : void
      {
         this._nickName = param1;
      }
      
      public function get duoduoId() : String
      {
         return this._duoduoId;
      }
      
      public function set duoduoId(param1:String) : void
      {
         this._duoduoId = param1;
      }
      
      public function get contribution() : int
      {
         return this._contribution;
      }
      
      public function get position() : int
      {
         return this._position;
      }
      
      public function set position(param1:int) : void
      {
         this._position = param1;
      }
      
      public function get onLine() : Boolean
      {
         return this._onLine;
      }
      
      public function set onLine(param1:Boolean) : void
      {
         this._onLine = param1;
      }
      
      public function get isMember() : Boolean
      {
         return this._isMember;
      }
      
      public function set isMember(param1:Boolean) : void
      {
         this._isMember = param1;
      }
   }
}

