// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.clothes
{
   import mmo.interfaces.material.IMaterialService;
   
   public interface IClothesService extends IMaterialService
   {
      
      function getClothesDataById(param1:int) : Clothes;
      
      function getClothesDataByNo(param1:String) : Clothes;
      
      function getClothesDatas() : Object;
      
      function getMyClothesInfoById(param1:int) : UserClothes;
      
      function getMyClothesInfos() : Array;
      
      function getMyAvatarInfo() : AvatarInfo;
      
      function getMyCurCustomizeSuitId() : int;
      
      function getMyCustomizeSuitInfo() : Vector.<CustomizeSuitInfo>;
      
      function getAvatarInfoByModelType(param1:int) : AvatarInfo;
      
      function getCurModelType() : int;
      
      function getOthersAvatarInfo(param1:String, param2:Function, param3:String = null) : void;
      
      function updateMyWearingClothes(param1:String, param2:int = 0) : void;
      
      function getSuitsData() : Object;
      
      function getMySuitsData() : Object;
      
      function getSuitDataById(param1:int) : ClothesSuit;
      
      function getConflictClothes(param1:int, param2:AvatarInfo) : Array;
      
      function isDressSuit(param1:int) : Boolean;
      
      function getBatchUsersWearingClothes(param1:String) : void;
      
      function updateCurCustomizeSuitId(param1:int) : void;
      
      function updateCustomizeSuit(param1:int, param2:int, param3:String) : void;
      
      function updateCustomizeSuitName(param1:int, param2:String) : void;
      
      function hasSuit(param1:int) : Boolean;
      
      function hasAllClothes(param1:Array) : Boolean;
   }
}

