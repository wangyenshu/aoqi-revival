// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.squad
{
   public class SquadInfo
   {
      
      private var _id:int;
      
      private var _name:String;
      
      private var _leader:String;
      
      private var _iconId:int;
      
      private var _iconColorId:int;
      
      private var _iconDescription:String;
      
      private var _notice:String;
      
      private var _construction:int;
      
      private var _honor:int;
      
      private var _level:int;
      
      private var _squadLength:int = 0;
      
      private var _members:Array = [];
      
      private var _bulletin:String;
      
      public function SquadInfo()
      {
         super();
      }
      
      public function parse(param1:Object) : void
      {
         this._id = param1.id;
         this._name = param1.teamName;
         this._leader = param1.leader;
         var _loc2_:Array = this.parseIcon(param1.icon);
         this._iconId = int(_loc2_[0]);
         this._iconColorId = int(_loc2_[1]);
         this._iconDescription = _loc2_[2];
         this._notice = param1.slogan;
         this._construction = param1.contribution;
         this._honor = param1.glory;
         this._level = param1.level;
         this._squadLength = param1.memberCount;
         this._bulletin = param1.bulletin;
      }
      
      private function parseIcon(param1:Object) : Array
      {
         return param1.toString().split(";");
      }
      
      public function get id() : int
      {
         return this._id;
      }
      
      public function get name() : String
      {
         return this._name;
      }
      
      public function get leader() : String
      {
         return this._leader;
      }
      
      public function set leader(param1:String) : void
      {
         this._leader = param1;
      }
      
      public function get iconId() : int
      {
         return this._iconId;
      }
      
      public function get iconColorId() : int
      {
         return this._iconColorId;
      }
      
      public function get iconDescription() : String
      {
         return this._iconDescription;
      }
      
      public function get notice() : String
      {
         return this._notice;
      }
      
      public function get construction() : int
      {
         return this._construction;
      }
      
      public function get honor() : int
      {
         return this._honor;
      }
      
      public function get level() : int
      {
         return this._level;
      }
      
      public function get squadLength() : int
      {
         return this._squadLength;
      }
      
      public function get bulletin() : String
      {
         return this._bulletin;
      }
      
      public function set bulletin(param1:String) : void
      {
         this._bulletin = param1;
      }
   }
}

