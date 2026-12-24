// REVIVAL: a stand-in written by tools/gen_standins.py: the 精灵 skins of changepetskinv3 came after 2014: no skins
package mmo.revival.standin
{
   import flash.display.MovieClip;
   import flash.events.EventDispatcher;
   import mmo.interfaces.InitServiceEvent;
   import mmo.interfaces.changepetskin.IChangePetSkinService;
   import mmo.interfaces.changepetskin.IInteractiveHDPosterUnit;
   import mmo.interfaces.changepetskin.IPetSkin;
   import mmo.interfaces.changepetskin.IPetSkinFusionPoster;
   import mmo.interfaces.changepetskin.IPetSkinMultiForm;
   import mmo.interfaces.pet.data.IPetCV;

   public class ChangePetSkinService2014 extends EventDispatcher implements IChangePetSkinService
   {
      public function ChangePetSkinService2014()
      {
         super();
      }

      public function init() : void
      {
         this.dispatchEvent(new InitServiceEvent(InitServiceEvent.onInited, {}));
      }

      public function showSkinCollectionPanel() : void
      {
      }

      public function showSkinEvolvePanel(param1:Function = null) : void
      {
         if(param1 != null)
         {
            try
            {
               param1();
            }
            catch(e:Error)
            {
            }
         }
      }

      public function showSkinEvolvePosterPanel(param1:int) : void
      {
      }

      public function viewEffectByRaceId(param1:int, param2:Function = null) : void
      {
         if(param2 != null)
         {
            try
            {
               param2();
            }
            catch(e:Error)
            {
            }
         }
      }

      public function showUseDetailPanel() : void
      {
      }

      public function get changedSkinPetIds() : Array
      {
         return [];
      }

      public function showSwithcPetSkinPanel(param1:int, param2:Function = null) : void
      {
         if(param2 != null)
         {
            try
            {
               param2();
            }
            catch(e:Error)
            {
            }
         }
      }

      public function showSkinSharePanel(param1:int, param2:Function = null, param3:Function = null) : void
      {
         if(param2 != null)
         {
            try
            {
               param2();
            }
            catch(e:Error)
            {
            }
         }
         if(param3 != null)
         {
            try
            {
               param3();
            }
            catch(e:Error)
            {
            }
         }
      }

      public function checkHadGotSkinByRaceId(param1:int) : Boolean
      {
         return false;
      }

      public function getSwitchSkinPetRaceIds(param1:int, param2:Boolean = true) : Array
      {
         return [];
      }

      public function isSkin(param1:int) : Boolean
      {
         return false;
      }

      public function getSuitableRaceIdBySkinId(param1:int) : Array
      {
         return [];
      }

      public function getGroupAllSkinIdByOne(param1:int) : Array
      {
         return [];
      }

      public function showPutPet2GetSkinPanel(param1:int, param2:Function = null, param3:MovieClip = null, param4:Object = null) : void
      {
         if(param2 != null)
         {
            try
            {
               param2();
            }
            catch(e:Error)
            {
            }
         }
      }

      public function checkHadBuyedSkinByRaceId(param1:int) : Boolean
      {
         return false;
      }

      public function showSkinTransferPanel() : void
      {
      }

      public function showSkinDetailPanel(param1:int) : void
      {
      }

      public function showSkinDetailPanelNew(param1:int, param2:Function = null) : void
      {
         if(param2 != null)
         {
            try
            {
               param2();
            }
            catch(e:Error)
            {
            }
         }
      }

      public function hasSkinDetailPanelNew(param1:int) : Boolean
      {
         return false;
      }

      public function getFusionPoster(param1:int) : IPetSkinFusionPoster
      {
         return null;
      }

      public function getMultiForm(param1:int) : IPetSkinMultiForm
      {
         return null;
      }

      public function getAllPetSkins() : Vector.<IPetSkin>
      {
         return new Vector.<IPetSkin>();
      }

      public function getRaceIdByGroupId(param1:int) : int
      {
         return 0;
      }

      public function getLatestRaceIdByRaceId(param1:int) : int
      {
         return 0;
      }

      public function getPetCV(param1:int) : IPetCV
      {
         return null;
      }

      public function isPoster(param1:int) : Boolean
      {
         return false;
      }

      public function getXChangeableDependentId(param1:int) : int
      {
         return 0;
      }

      public function getInteractiveHDPosterUnit(param1:int, param2:Boolean = true) : IInteractiveHDPosterUnit
      {
         return null;
      }

      public function isCustomPosterActive(param1:int) : Boolean
      {
         return false;
      }

      public function rollCustomPoster(param1:int) : Object
      {
         return null;
      }

      public function composeCustomPosterScheme(param1:int, param2:int, param3:int, param4:int, param5:Function) : void
      {
         if(param5 != null)
         {
            try
            {
               param5();
            }
            catch(e:Error)
            {
            }
         }
      }

      public function startCustomPosterSession() : void
      {
      }
   }
}
