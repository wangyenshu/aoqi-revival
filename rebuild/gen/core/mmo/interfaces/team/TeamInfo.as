// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.team
{
   import mmo.interfaces.pet.data.PetBriefInfo;
   
   public class TeamInfo
   {
      
      private var _id:int;
      
      private var _teamName:String;
      
      private var _destination:String;
      
      private var _state:int;
      
      private var _leader:String;
      
      private var _members:Object = {};
      
      private var _teamLength:int = 0;
      
      private var _memberArray:Array = [];
      
      private var _formationInfos:String;
      
      public function TeamInfo(param1:int, param2:String, param3:String, param4:int, param5:Array, param6:String)
      {
         var _loc7_:Object = null;
         super();
         this._id = param1;
         this._teamName = param2;
         this._destination = param3;
         this._state = param4;
         this._memberArray = param5;
         for each(_loc7_ in param5)
         {
            this._members[_loc7_.un] = new TeamMemberInfo(_loc7_.un,_loc7_.nn,_loc7_.fid,_loc7_.fn,_loc7_.fic,_loc7_.il,_loc7_.pil,_loc7_.nnc);
            ++this._teamLength;
            if(Boolean(_loc7_.il))
            {
               this._leader = _loc7_.un;
            }
         }
         this._formationInfos = param6;
      }
      
      public function get formationInfos() : String
      {
         return this._formationInfos;
      }
      
      public function get id() : int
      {
         return this._id;
      }
      
      public function get leader() : String
      {
         return this._leader;
      }
      
      public function get state() : int
      {
         return this._state;
      }
      
      public function get destination() : String
      {
         return this._destination;
      }
      
      public function get teamName() : String
      {
         return this._teamName;
      }
      
      public function get members() : Object
      {
         return this._members;
      }
      
      public function get teamLength() : int
      {
         return this._teamLength;
      }
      
      public function addMember(param1:TeamMemberInfo) : void
      {
         if(this._members[param1.userName] == null)
         {
            this._members[param1.userName] = param1;
            ++this._teamLength;
         }
      }
      
      public function removeMember(param1:String) : void
      {
         if(this._members[param1] != null)
         {
            delete this.members[param1];
            --this._teamLength;
         }
      }
      
      public function changeLeader(param1:String) : void
      {
         (this.members[this._leader] as TeamMemberInfo).isleader = false;
         this._leader = param1;
         (this.members[this._leader] as TeamMemberInfo).isleader = true;
      }
      
      public function isTeamMember(param1:String) : Boolean
      {
         var _loc2_:TeamMemberInfo = null;
         for each(_loc2_ in this._members)
         {
            if(_loc2_.userName == param1)
            {
               return true;
            }
         }
         return false;
      }
      
      public function get memberArray() : Array
      {
         return this._memberArray;
      }
      
      public function updateMemberPetList(param1:String, param2:Array) : void
      {
         var _loc4_:Object = null;
         TeamMemberInfo(this.members[param1]).petInfoList = param2;
         var _loc3_:int = 0;
         while(_loc3_ < this._memberArray.length)
         {
            _loc4_ = this._memberArray[_loc3_];
            if(_loc4_.un == param1)
            {
               _loc4_.pil = param2;
               return;
            }
            _loc3_++;
         }
      }
      
      public function updatePetHp(param1:Array) : void
      {
         var _loc3_:Object = null;
         var _loc4_:String = null;
         var _loc5_:TeamMemberInfo = null;
         var _loc6_:Object = null;
         var _loc7_:PetBriefInfo = null;
         if(param1 == null)
         {
            return;
         }
         var _loc2_:int = 0;
         while(_loc2_ < param1.length)
         {
            _loc3_ = param1[_loc2_];
            _loc4_ = _loc3_.un;
            _loc5_ = this._members[_loc4_];
            if(_loc5_ != null)
            {
               for each(_loc6_ in _loc3_.cl)
               {
                  _loc7_ = _loc5_.getPetById(_loc6_.id);
                  if(_loc7_ != null)
                  {
                     _loc7_.parse(_loc6_);
                  }
               }
            }
            _loc2_++;
         }
      }
   }
}

