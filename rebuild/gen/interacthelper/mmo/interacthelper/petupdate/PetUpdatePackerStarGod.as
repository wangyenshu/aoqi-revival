// LATER: decompiled from the live interact/interacthelper (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.interacthelper.petupdate
{
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import mmo.common.DisplayUtil;
   import mmo.common.dialog.NewDialog;
   import mmo.common.dialog.NewDialogWithCallback;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.material.stargod.IStarGodItemService;
   import mmo.interfaces.pet.data.PetBriefInfo;
   import mmo.interfaces.pet.data.PetStarGod;
   import mmo.interfaces.stargod.IStarGodService;
   import mmo.play.dialog.InteractUtil;
   
   public class PetUpdatePackerStarGod extends PetUpdatePacker
   {
      
      private var starGodItemService:IStarGodItemService = ServiceContainer.getService(IStarGodItemService);
      
      private var starGodService:IStarGodService = ServiceContainer.getService(IStarGodService);
      
      private var petGodIndex:int = -1;
      
      public function PetUpdatePackerStarGod(param1:MovieClip)
      {
         super(param1);
      }
      
      override protected function clickHelperExtInit() : void
      {
         _clickHelper.regRegexFunc("btnStarGodUpdate_*",this.onUpdateStarGodClick);
      }
      
      override protected function updateChoosePetInfo() : void
      {
         var _loc4_:Sprite = null;
         var _loc5_:Sprite = null;
         var _loc1_:PetBriefInfo = _petDataService.getPetByPetId(_petUpdateInfo.initPetId);
         if(_loc1_ == null)
         {
            return;
         }
         DisplayUtil.updateTxtField("txtPetName",_loc1_.name,_res);
         var _loc2_:PetStarGod = _loc1_.starGod;
         var _loc3_:int = 0;
         while(_loc3_ < 3)
         {
            _loc4_ = _res["star_" + _loc3_];
            DisplayUtil.clearContainer(_loc4_);
            DisplayObject(_res["btnStarGodUpdate_" + _loc3_]).visible = false;
            if(_loc3_ < _loc2_.slots.length)
            {
               if(_loc2_.slots[_loc3_].isAvalible())
               {
                  DisplayObject(_res["btnStarGodUpdate_" + _loc3_]).visible = true;
                  _loc5_ = this.starGodService.getStarGod(_loc2_.slots[_loc3_].toString(),_loc3_);
                  _loc5_.y = -40;
                  _loc4_.addChild(_loc5_);
               }
            }
            _loc3_++;
         }
      }
      
      private function onUpdateStarGodClick(param1:String) : void
      {
         if(Boolean(_petUpdateInfo.isCheckAnti) && Boolean(_interactHelper.isVeryTiredWithTips()))
         {
            return;
         }
         var _loc2_:Array = param1.split("_");
         this.petGodIndex = parseInt(_loc2_[1]);
         var _loc3_:PetBriefInfo = _petDataService.getPetByPetId(_petUpdateInfo.initPetId);
         var _loc4_:int = _loc3_.starGod.slots[this.petGodIndex].isAvalible() ? int(_loc3_.starGod.slots[this.petGodIndex].level) : 0;
         if(_loc4_ >= _petUpdateInfo.stargod_max_level)
         {
            NewDialog.showFailMessage(_petUpdateInfo.Tips_OverStarGod_MaxLevel);
            return;
         }
         _petUpdateInfo.setLearnUpdateEndFunc(this.starGodUpdateEndHandle);
         InteractUtil.applyCallback(_petUpdateInfo.updateFun,[_petUpdateInfo.initPetId,this.petGodIndex]);
      }
      
      private function starGodUpdateEndHandle(param1:Object, param2:int, param3:Function = null) : void
      {
         var msg:String = null;
         var params:Object = param1;
         var absorbValue:int = param2;
         var callback:Function = param3;
         if(absorbValue > 0)
         {
            msg = "恭喜你！成功提升" + absorbValue.toString() + "点星神经验啦！";
            NewDialogWithCallback.showSucceedMessage(msg,function():*
            {
               handleEnd(callback);
            });
         }
         else
         {
            this.handleEnd(callback);
         }
      }
      
      private function handleEnd(param1:Function = null) : void
      {
         if(_petUpdateInfo.starGodUpdateEndDefaultCheck)
         {
            InteractUtil.applyCallback(this.updateEndCheck);
         }
         else
         {
            InteractUtil.applyCallback(param1);
         }
      }
      
      private function updateEndCheck() : void
      {
         if(InteractUtil.isAllFullLevel(_petUpdateInfo.initPetId,_petUpdateInfo.stargod_max_level))
         {
            _petUpdateInfo.setInitPetId(-1);
            updatePetChoose();
            NewDialog.showFailMessage("你的精灵装备的所有星神都已经满级啦！更换一只精灵再来吸收星神经验吧！");
            return;
         }
         updatePetChoose();
      }
   }
}

