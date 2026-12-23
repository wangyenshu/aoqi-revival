// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.petdragon
{
   import flash.display.Sprite;
   import mmo.interfaces.IInitService;
   
   public interface IPetDragonService extends IInitService
   {
      
      function showMainPanel() : void;
      
      function showWarehousePanel() : void;
      
      function showChooseDragonPanel(param1:Function = null, param2:String = null) : void;
      
      function handGainPetDragonCmd(param1:Boolean = false) : void;
      
      function enterDragonTemple(param1:String, param2:String = null) : void;
      
      function getMyPetDragonByDragonId(param1:int) : PetDragonInfo;
      
      function getAllMyPetDragons() : Array;
      
      function getAllMyWarehousePetDragons() : Array;
      
      function getAllMyMarketPetDragons() : Array;
      
      function getMyDisplayPetDragon() : PetDragonInfo;
      
      function showPlayerDragon(param1:String, param2:PetDragonInfo, param3:String = "") : void;
      
      function getDisplayPetDragonByUserName(param1:String, param2:Function = null) : void;
      
      function getPetDragonDefine(param1:int) : PetDragonDefine;
      
      function getPetDragonLevelDefine(param1:int, param2:int) : PetDragonLevelDefine;
      
      function loadPetDragonIcon(param1:int, param2:int, param3:Sprite, param4:Boolean = false, param5:Boolean = true) : void;
      
      function loadPetDragonIconByInfo(param1:PetDragonInfo, param2:int, param3:Sprite, param4:Sprite = null, param5:Sprite = null, param6:Boolean = true) : void;
   }
}

