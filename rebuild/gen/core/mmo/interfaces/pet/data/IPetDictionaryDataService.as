// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.data
{
   import flash.display.Sprite;
   import flash.geom.Point;
   import mmo.interfaces.IService;
   
   public interface IPetDictionaryDataService extends IService
   {
      
      function getDataItemByRaceId(param1:int) : PetDictionaryDataItem;
      
      function getAllDatas() : Object;
      
      function regExtPetData(param1:Array) : void;
      
      function applyAttAndJobFilter(param1:Array, param2:Sprite, param3:Function, param4:Point = null, param5:Point = null, param6:Sprite = null) : IAttAndJobFilterModule;
      
      function getPetCV(param1:int) : IPetCV;
      
      function getPetActionCount(param1:int) : int;
      
      function getPetActionArea(param1:int) : Array;
      
      function getPetRecommendRedStarIds(param1:int, param2:Boolean = true) : Array;
   }
}

