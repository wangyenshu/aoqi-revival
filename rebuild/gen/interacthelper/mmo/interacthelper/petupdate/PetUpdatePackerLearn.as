// LATER: decompiled from the live interact/interacthelper (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.interacthelper.petupdate
{
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.text.TextField;
   import mmo.common.DisplayUtil;
   import mmo.common.dialog.NewDialog;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.interacthelper.update.PetUpdateInfo;
   import mmo.interfaces.materialuse.IMaterialUseService;
   import mmo.interfaces.pet.data.IPetDictionaryDataService;
   import mmo.interfaces.pet.data.PetBriefInfo;
   import mmo.play.dialog.InteractUtil;
   
   public class PetUpdatePackerLearn extends PetUpdatePacker
   {
      
      private var petAppIndex:int = -1;
      
      public function PetUpdatePackerLearn(param1:MovieClip)
      {
         super(param1);
      }
      
      override protected function clickHelperExtInit() : void
      {
         _clickHelper.regRegexFunc("btnLearnUpdate_*",this.onUpdateLearnClick);
      }
      
      override protected function updateChoosePetInfo() : void
      {
         var _loc3_:int = 0;
         var _loc4_:* = undefined;
         var _loc5_:Sprite = null;
         var _loc1_:PetBriefInfo = _petDataService.getPetByPetId(_petUpdateInfo.initPetId);
         this.updateRecommend(_loc1_);
         if(_loc1_ == null)
         {
            return;
         }
         var _loc2_:int = 0;
         while(_loc2_ < 8)
         {
            _loc3_ = int(_loc1_.getAppPropertyByKey(_loc2_));
            DisplayUtil.updateTxtField("txtApp_" + _loc2_,_loc3_,_res);
            _loc4_ = _res["btnLearnUpdate_" + _loc2_];
            _interactHelper.clearFiltersWithTips(_loc4_);
            _loc5_ = _res["btnLearnUpdate_" + _loc2_] as Sprite;
            if(_loc5_ != null)
            {
               _loc5_.mouseChildren = false;
            }
            if(_petUpdateInfo.learn_auto_check_singleBtnUpdate)
            {
               if(_loc3_ >= _petUpdateInfo.learn_max_singleApp_num)
               {
                  _interactHelper.applyGrayWithTips(_loc4_,_petUpdateInfo.Tips_Learn_SingleAppBtnUpdateOver);
               }
            }
            _loc2_++;
         }
         DisplayUtil.updateTxtField("txtTotalApp",PetUpdateInfo.getTotalPetApp(_petUpdateInfo.initPetId),_res);
         DisplayUtil.updateTxtField("txtPetName",_loc1_.name,_res);
      }
      
      private function updateRecommend(param1:PetBriefInfo) : void
      {
         var _loc3_:IPetDictionaryDataService = null;
         var _loc4_:String = null;
         var _loc5_:Array = null;
         var _loc2_:MovieClip = _res["mcRecommend"];
         if(_loc2_ == null)
         {
            return;
         }
         if(param1 == null)
         {
            _loc2_.gotoAndStop(1);
         }
         else
         {
            _loc2_.gotoAndStop(2);
            _loc3_ = ServiceContainer.getService(IPetDictionaryDataService);
            _loc4_ = _loc3_.getDataItemByRaceId(param1.raceId).reLearnPower;
            _loc5_ = _loc4_.split(",");
            (_loc2_["mcLearn_1"] as MovieClip).gotoAndStop(_loc5_[0]);
            (_loc2_["mcLearn_2"] as MovieClip).gotoAndStop(_loc5_[1]);
            if(_loc5_.length >= 3)
            {
               (_loc2_["mcLearn_3"] as MovieClip).visible = true;
               (_loc2_["mcLearn_3"] as MovieClip).gotoAndStop(_loc5_[2]);
            }
            else
            {
               (_loc2_["mcLearn_3"] as MovieClip).visible = false;
            }
         }
      }
      
      private function onUpdateLearnClick(param1:String) : void
      {
         if(Boolean(_petUpdateInfo.isCheckAnti) && Boolean(_interactHelper.isVeryTiredWithTips()))
         {
            return;
         }
         var _loc2_:PetBriefInfo = _petDataService.getPetByPetId(_petUpdateInfo.initPetId);
         if(PetUpdateInfo.getTotalPetApp(_petUpdateInfo.initPetId) >= _petUpdateInfo.learn_max_totalApp_num)
         {
            NewDialog.showFailMessage(_petUpdateInfo.Tips_OverLearn_TotalApp);
            return;
         }
         var _loc3_:Array = param1.split("_");
         this.petAppIndex = parseInt(_loc3_[1]);
         var _loc4_:int = parseInt(TextField(_res["txtApp_" + this.petAppIndex]).text);
         if(_loc4_ >= _petUpdateInfo.learn_max_singleApp_num)
         {
            NewDialog.showFailMessage(_petUpdateInfo.Tips_OverLearn_SingleApp);
            return;
         }
         _petUpdateInfo.setLearnUpdateEndFunc(this.learnUpdateEndHandle);
         InteractUtil.applyCallback(_petUpdateInfo.updateFun,[_petUpdateInfo.initPetId,this.petAppIndex]);
      }
      
      private function learnUpdateEndHandle(param1:Object, param2:int, param3:int, param4:int, param5:Function = null) : void
      {
         var params:Object = param1;
         var choosePetId:int = param2;
         var petAppIndex:int = param3;
         var preAppNum:int = param4;
         var callback:Function = param5;
         var service:IMaterialUseService = ServiceContainer.getService(IMaterialUseService);
         service.showLearnChangePanel(choosePetId,petAppIndex,preAppNum,function():*
         {
            if(_petUpdateInfo.learnUpdateEndDefaultCheck)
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
         if(PetUpdateInfo.getTotalPetApp(_petUpdateInfo.initPetId) >= _petUpdateInfo.learn_max_totalApp_num)
         {
            _petUpdateInfo.setInitPetId(-1);
            updatePetChoose();
            NewDialog.showFailMessage("你的精灵已经满510点学习力啦！更换一只精灵再来吸收学习力吧！");
            return;
         }
         updatePetChoose();
      }
   }
}

