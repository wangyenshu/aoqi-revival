// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.aoqi.reward.pet
{
   import mmo.interfaces.changepetskin.IChangePetSkinService;
   import mmo.interfaces.pet.data.IPetDataService;
   import mmo.play.dialog.InteractUtil;
   import mmo.play.globalfunctions.forSvc;
   
   public class ActPetPool
   {
      
      private var _pets:Object = {};
      
      public function ActPetPool()
      {
         super();
      }
      
      public function getByRace(param1:int) : ActPetPrize
      {
         if(this.hasRace(param1))
         {
            return this._pets[param1];
         }
         throw new Error("raceId:" + param1 + " does not exist.");
      }
      
      public function hasRace(param1:int) : Boolean
      {
         return this._pets.hasOwnProperty(param1.toString());
      }
      
      public function pushPet(param1:ActPetPrize) : void
      {
         var _loc2_:ActPetPrize = null;
         if(this.hasRace(param1.raceId))
         {
            _loc2_ = this.getByRace(param1.raceId);
            param1.petState = _loc2_.petState;
         }
         else
         {
            this._pets[param1.raceId] = param1;
         }
      }
      
      public function updateStates(param1:Function) : void
      {
         var callback:Function = param1;
         this.updateCommonPets(function():void
         {
            updateSkins(callback);
         });
      }
      
      private function updateCommonPets(param1:Function) : void
      {
         var commonPets:Array = null;
         var callback:Function = param1;
         commonPets = this.getAllPetRaces(function(param1:ActPetPrize):Boolean
         {
            return param1.isCommonPet;
         });
         forSvc(IPetDataService,function(param1:IPetDataService):void
         {
            var svc:IPetDataService = param1;
            svc.getPetStateByRaceIds(commonPets,function(param1:Array, param2:Array):void
            {
               var arrayGainStates:Array = param1;
               var arrayOpenStates:Array = param2;
               commonPets.forEach(function(param1:int, param2:int, ... rest):void
               {
                  getByRace(param1).setStateByParams(arrayOpenStates[param2],arrayGainStates[param2]);
               });
               InteractUtil.applyCallback(callback);
            });
         });
      }
      
      private function updateSkins(param1:Function) : void
      {
         var petSkins:Array = null;
         var callback:Function = param1;
         petSkins = this.getAllPetRaces(function(param1:ActPetPrize):Boolean
         {
            return param1.isSkin;
         });
         forSvc(IChangePetSkinService,function(param1:IChangePetSkinService):void
         {
            var svc:IChangePetSkinService = param1;
            petSkins.forEach(function(param1:int, param2:int, ... rest):void
            {
               var _loc4_:Boolean = Boolean(svc.checkHadGotSkinByRaceId(param1));
               getByRace(param1).setStateByParams(_loc4_,_loc4_);
            });
            InteractUtil.applyCallback(callback);
         });
      }
      
      private function getAllPetRaces(param1:Function) : Array
      {
         var _loc3_:String = null;
         var _loc2_:Array = [];
         for(_loc3_ in this._pets)
         {
            if(Boolean(param1(this._pets[_loc3_])))
            {
               _loc2_.push((this._pets[_loc3_] as ActPetPrize).raceId);
            }
         }
         return _loc2_;
      }
   }
}

