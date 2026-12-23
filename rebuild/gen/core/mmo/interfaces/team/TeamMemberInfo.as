// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.team
{
   import mmo.interfaces.pet.data.PetBriefInfo;
   
   public class TeamMemberInfo
   {
      
      private var _userName:String;
      
      private var _nickName:String;
      
      private var _nickCard:String;
      
      private var _familyId:int;
      
      private var _familyName:String;
      
      private var _familyIcon:int;
      
      private var _isLoadScene:Boolean;
      
      private var _isLeader:Boolean;
      
      private var _petInfoList:Array;
      
      private var _pets:Object = new Object();
      
      public function TeamMemberInfo(param1:String, param2:String, param3:int, param4:String, param5:int, param6:Boolean, param7:Array, param8:String)
      {
         var _loc9_:Object = null;
         super();
         this._userName = param1;
         this._nickName = param2;
         this._familyId = param3;
         this._familyName = param4;
         this._familyIcon = param5;
         this._isLeader = param6;
         this._petInfoList = param7;
         this._nickCard = param8;
         for each(_loc9_ in this._petInfoList)
         {
            this._pets[_loc9_.id] = PetBriefInfo.parseInfo(_loc9_);
         }
      }
      
      public function get userName() : String
      {
         return this._userName;
      }
      
      public function get nickName() : String
      {
         return this._nickName;
      }
      
      public function get nickCard() : String
      {
         return this._nickCard;
      }
      
      public function get familyId() : int
      {
         return this._familyId;
      }
      
      public function get familyName() : String
      {
         return this._familyName;
      }
      
      public function get familyIcon() : int
      {
         return this._familyIcon;
      }
      
      public function get isleader() : Boolean
      {
         return this._isLeader;
      }
      
      public function get petInfoList() : Array
      {
         return this._petInfoList;
      }
      
      public function set petInfoList(param1:Array) : void
      {
         var _loc2_:Object = null;
         this._petInfoList = param1;
         this._pets = new Object();
         for each(_loc2_ in this._petInfoList)
         {
            this._pets[_loc2_.id] = PetBriefInfo.parseInfo(_loc2_);
         }
      }
      
      public function getPetById(param1:int) : PetBriefInfo
      {
         return this._pets[param1];
      }
      
      public function get isLoadScene() : Boolean
      {
         return this._isLoadScene;
      }
      
      public function setLoadScene(param1:Boolean) : void
      {
         this._isLoadScene = param1;
      }
      
      public function set isleader(param1:Boolean) : void
      {
         this._isLeader = param1;
      }
   }
}

