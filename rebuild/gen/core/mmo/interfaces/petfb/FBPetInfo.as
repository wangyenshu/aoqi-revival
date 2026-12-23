// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.petfb
{
   public class FBPetInfo
   {
      
      public var fbName:String;
      
      public var nickName:String;
      
      public var commendLv:int;
      
      public var zoneId:int;
      
      public var fbId:int;
      
      public var isBossFb:int;
      
      public var isMaster:int;
      
      public var fbDisplayId:int;
      
      public var petInfos:Array;
      
      public var bonusStr:String;
      
      public var dropStr:String;
      
      public var locations:Array;
      
      public var requirePlayerNum:int;
      
      public var appearPetLocations:Array;
      
      public function FBPetInfo(param1:String, param2:String, param3:int, param4:int, param5:int, param6:int, param7:int, param8:int, param9:Array, param10:String, param11:String, param12:int = 0, param13:Array = null)
      {
         super();
         this.fbName = param1;
         this.nickName = param2;
         this.commendLv = param3;
         this.zoneId = param4;
         this.fbId = param5;
         this.isBossFb = param6;
         this.isMaster = param7;
         this.fbDisplayId = param8;
         this.petInfos = param9;
         this.bonusStr = param10;
         this.dropStr = param11;
         this.locations = param13;
         this.requirePlayerNum = param12;
         this.appearPetLocations = this.appearPetLocations;
      }
   }
}

