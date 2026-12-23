// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.petrace
{
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.changepetskin.IChangePetSkinService;
   import mmo.interfaces.multipleformpet.IMultipleFormPetService;
   
   public class PetRaceUtil
   {
      
      public function PetRaceUtil()
      {
         super();
      }
      
      public static function checkIsTargetRaceId(param1:int, param2:Array) : Boolean
      {
         if(param2 == null || param2.length <= 0)
         {
            return false;
         }
         if(param2.indexOf(param1) >= 0)
         {
            return true;
         }
         var _loc3_:Array = getAllSkinAndPetRaceIds(param2);
         return _loc3_.indexOf(param1) >= 0;
      }
      
      public static function getPetOriginalRaceIds(param1:int, param2:Boolean = true) : Array
      {
         var _loc4_:Array = null;
         var _loc3_:int = int(resetRealPetRaceIds([param1])[0]);
         if(param2)
         {
            return checkAddAllMultiFormIds([_loc3_]);
         }
         return [_loc3_];
      }
      
      public static function getSkinPetRealRaceId(param1:int) : int
      {
         var _loc2_:IChangePetSkinService = ServiceContainer.getService(IChangePetSkinService);
         var _loc3_:Array = _loc2_.getSwitchSkinPetRaceIds(param1);
         if(Boolean(_loc3_) && _loc3_.length > 0)
         {
            return _loc3_[0];
         }
         return param1;
      }
      
      public static function getAllSkinAndPetRaceIds(param1:Array) : Array
      {
         if(param1 == null || param1.length <= 0)
         {
            return param1;
         }
         param1 = resetRealPetRaceIds(param1);
         param1 = checkAddAllMultiFormIds(param1);
         return checkAddAllSkinIds(param1);
      }
      
      public static function resetRealPetRaceIds(param1:Array) : Array
      {
         var arrayAllPetIds:Array;
         var len:int;
         var i:int;
         var raceId:int = 0;
         var arrayTemp:Array = null;
         var skinRaceId:int = 0;
         var arrPets:Array = param1;
         var skinSvc:IChangePetSkinService = ServiceContainer.getService(IChangePetSkinService);
         if(skinSvc == null)
         {
            ServiceContainer.tryGetService(IChangePetSkinService,function(param1:IChangePetSkinService, param2:Object = null):*
            {
            });
            return arrPets;
         }
         arrayAllPetIds = [];
         len = int(arrPets.length);
         i = 0;
         while(i < len)
         {
            raceId = int(arrPets[i]);
            arrayTemp = skinSvc.getSwitchSkinPetRaceIds(raceId);
            if(arrayTemp == null || arrayTemp.length == 0)
            {
               if(arrayAllPetIds.indexOf(raceId) < 0)
               {
                  arrayAllPetIds.push(raceId);
               }
            }
            else
            {
               skinRaceId = int(arrayTemp[0]);
               if(arrayAllPetIds.indexOf(skinRaceId) < 0)
               {
                  arrayAllPetIds.push(skinRaceId);
               }
            }
            i++;
         }
         return arrayAllPetIds;
      }
      
      public static function checkAddAllSkinIds(param1:Array) : Array
      {
         var _loc6_:int = 0;
         var _loc7_:Array = null;
         var _loc8_:int = 0;
         var _loc9_:int = 0;
         if(param1 == null || param1.length <= 0)
         {
            return param1;
         }
         var _loc2_:IChangePetSkinService = ServiceContainer.getService(IChangePetSkinService);
         var _loc3_:Array = param1.concat();
         var _loc4_:int = int(param1.length);
         var _loc5_:int = 0;
         while(_loc5_ < _loc4_)
         {
            _loc6_ = int(param1[_loc5_]);
            _loc7_ = _loc2_.getSwitchSkinPetRaceIds(_loc6_);
            if(!(_loc7_ == null || _loc7_.length == 0))
            {
               _loc8_ = 0;
               while(_loc8_ < _loc7_.length)
               {
                  _loc9_ = int(_loc7_[_loc8_]);
                  if(_loc3_.indexOf(_loc9_) < 0)
                  {
                     _loc3_.push(_loc9_);
                  }
                  _loc8_++;
               }
            }
            _loc5_++;
         }
         return _loc3_;
      }
      
      public static function checkAddAllMultiFormIds(param1:Array) : Array
      {
         var arrayAllPetIds:Array;
         var len:int;
         var i:int;
         var raceId:int = 0;
         var arrayTemp:Array = null;
         var j:int = 0;
         var skinRaceId:int = 0;
         var arrPets:Array = param1;
         var multipleFormPetService:IMultipleFormPetService = ServiceContainer.getService(IMultipleFormPetService);
         if(multipleFormPetService == null)
         {
            ServiceContainer.tryGetService(IChangePetSkinService,function(param1:IChangePetSkinService, param2:Object = null):*
            {
            });
            ServiceContainer.tryGetService(IMultipleFormPetService,function(param1:IMultipleFormPetService, param2:Object = null):*
            {
            });
            return arrPets;
         }
         if(arrPets == null || arrPets.length <= 0)
         {
            return arrPets;
         }
         arrayAllPetIds = [];
         len = int(arrPets.length);
         i = 0;
         while(i < len)
         {
            raceId = int(arrPets[i]);
            if(arrayAllPetIds.indexOf(raceId) < 0)
            {
               arrayAllPetIds.push(raceId);
               arrayTemp = multipleFormPetService.getSwitchPetRaceIds(raceId);
               if(!(arrayTemp == null || arrayTemp.length == 0))
               {
                  j = 0;
                  while(j < arrayTemp.length)
                  {
                     skinRaceId = int(arrayTemp[j]);
                     if(arrayAllPetIds.indexOf(skinRaceId) < 0)
                     {
                        arrayAllPetIds.push(skinRaceId);
                     }
                     j++;
                  }
               }
            }
            i++;
         }
         return arrayAllPetIds;
      }
   }
}

