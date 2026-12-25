// LATER: decompiled from the live interact/interacthelper (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.interacthelper.petupdate
{
   import flash.display.MovieClip;
   import mmo.common.DisplayUtil;
   import mmo.common.dialog.NewDialog;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.materialuse.IMaterialUseService;
   import mmo.interfaces.pet.data.PetBriefInfo;
   import mmo.interfaces.pet.data.PetGiftType;
   import mmo.play.dialog.InteractUtil;
   
   public class PetUpdatePackerGenius extends PetUpdatePacker
   {
      
      public function PetUpdatePackerGenius(param1:MovieClip)
      {
         super(param1);
      }
      
      override protected function clickHelperExtInit() : void
      {
         _clickHelper.regClickFunc("btnGeniusUpdate",this.onGeniusUpdateClick);
      }
      
      override protected function updateChoosePetInfo() : void
      {
         var _loc1_:PetBriefInfo = _petDataService.getPetByPetId(_petUpdateInfo.initPetId);
         DisplayUtil.updateTxtField("txtGiftDec",_loc1_.giftDesc,_res);
         DisplayUtil.updateTxtField("txtPetName",_loc1_.name,_res);
      }
      
      private function onGeniusUpdateClick() : void
      {
         var _loc2_:String = null;
         var _loc3_:String = null;
         if(Boolean(_petUpdateInfo.isCheckAnti) && Boolean(_interactHelper.isVeryTiredWithTips()))
         {
            return;
         }
         var _loc1_:PetBriefInfo = _petDataService.getPetByPetId(_petUpdateInfo.initPetId);
         if(_loc1_.gift >= _petUpdateInfo.genius_max_gift_id)
         {
            _loc2_ = _loc1_.giftDesc;
            _loc3_ = _petUpdateInfo.Tips_OverGenius_MaxGiftId.replace("#giftDesc#",_loc2_);
            NewDialog.showFailMessage(_loc3_);
            return;
         }
         _petUpdateInfo.setGeniusUpdateEndFunc(this.geniusUpdateEndHandle);
         InteractUtil.applyCallback(_petUpdateInfo.updateFun,[_petUpdateInfo.initPetId]);
      }
      
      private function geniusUpdateEndHandle(param1:Object, param2:Object, param3:Function = null) : void
      {
         var params:Object = param1;
         var oldPetParams:Object = param2;
         var callback:Function = param3;
         var oldGiftList:Array = String(oldPetParams["ogl"]).split("#");
         var service:IMaterialUseService = ServiceContainer.getService(IMaterialUseService);
         service.showGeniusChangePanel(oldPetParams["petId"],oldGiftList,oldPetParams["og"],function():*
         {
            if(_petUpdateInfo.geniusUpdateEndDefaultCheck)
            {
               InteractUtil.applyCallback(updateEndCheck);
            }
            else
            {
               InteractUtil.applyCallback(callback);
            }
         });
      }
      
      private function updateEndCheck() : void
      {
         var _loc2_:String = null;
         var _loc1_:PetBriefInfo = _petDataService.getPetByPetId(_petUpdateInfo.initPetId);
         if(_loc1_.gift >= _petUpdateInfo.genius_max_gift_id)
         {
            _petUpdateInfo.setInitPetId(-1);
            updatePetChoose();
            _loc2_ = PetGiftType.valueOf(_petUpdateInfo.genius_max_gift_id).name;
            NewDialog.showFailMessage("你的精灵已经" + _loc2_ + "啦！更换一只未达" + _loc2_ + "的精灵再增加天赋吧！");
            return;
         }
         updatePetChoose();
      }
   }
}

