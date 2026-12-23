// LATER: decompiled from the live map/map_service.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.map.search
{
   import flash.display.SimpleButton;
   import flash.display.Sprite;
   import flash.text.TextField;
   import mmo.config.ConfigReader;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.pet.data.PetDictionaryDataItem;
   import mmo.interfaces.pet.peticon.IPetIcon;
   import mmo.interfaces.pet.peticon.PetIconContainer;
   import mmo.interfaces.pet.peticon.PetIconEvent;
   import mmo.interfaces.pet.peticon.PetIconType;
   import mmo.interfaces.petcollection.IPetCollection;
   import mmo.loader.error.HttpCollectClientLogService;
   import mmo.region.Translator;
   import mmo.util.component.page.PageComponentEvent;
   import mmo.util.component.tabhost.TabHost;
   
   public class PetSearchPanel extends SearchPanelBase
   {
      
      private var btnGoArr:Array = [];
      
      private var tmpScenes:Array = [];
      
      private var petContainerArr:Array = [];
      
      private var tmpRaceIds:Array = [];
      
      public function PetSearchPanel(param1:Sprite, param2:int, param3:int, param4:TabHost = null)
      {
         super(param1,param2,param3,param4);
      }
      
      override protected function initComponent() : void
      {
         super.initComponent();
      }
      
      override protected function getData(param1:Function) : void
      {
         var _loc2_:Array = SceneMatchData.instance.getTotalPets();
         this.onRresh(_loc2_,param1);
      }
      
      private function onRresh(param1:Array, param2:Function) : void
      {
         var _loc9_:PetDictionaryDataItem = null;
         var _loc10_:PetDictionaryDataItem = null;
         var _loc11_:SimpleButton = null;
         var _loc12_:TextField = null;
         var _loc13_:Sprite = null;
         var _loc3_:Array = [];
         this.tmpScenes = [];
         this.tmpRaceIds = [];
         totalPageNum = int(Math.ceil(param1.length / perPageNum));
         totalPageNum = totalPageNum <= 0 ? 1 : totalPageNum;
         pagedataComponent.pagingDataPageComponent.updateTotalPage(totalPageNum);
         var _loc4_:int = int(pagedataComponent.pagingDataPageComponent.getCurrentPage);
         var _loc5_:int = (_loc4_ - 1) * perPageNum;
         var _loc6_:int = _loc4_ * perPageNum;
         var _loc7_:Array = param1.slice(_loc5_,_loc6_);
         var _loc8_:int = 0;
         while(_loc8_ < perPageNum)
         {
            _loc11_ = panel["btnGo_" + _loc8_];
            this.btnGoArr.push(_loc11_);
            _loc11_.visible = false;
            _loc12_ = page["info" + _loc8_]["info_raceId"];
            if(ConfigReader.instance.debug)
            {
               _loc12_.visible = true;
            }
            else
            {
               _loc12_.visible = false;
            }
            _loc13_ = panel["petContainer_" + _loc8_];
            _loc13_.visible = false;
            this.petContainerArr.push(_loc13_);
            _loc8_++;
         }
         _loc8_ = 0;
         for each(_loc9_ in _loc7_)
         {
            _loc3_.push({
               "info_petname":_loc9_.orgName,
               "info_raceId":_loc9_.raceId,
               "info_birthplace":Translator.translate(_loc9_.birthPlace)
            });
            this.tmpScenes.push(_loc9_.sendPlace);
            this.tmpRaceIds.push(_loc9_.raceId);
            if(_loc9_.sendPlace.length <= 0)
            {
               this.btnGoArr[_loc8_].visible = false;
            }
            else
            {
               this.btnGoArr[_loc8_].visible = true;
            }
            while(this.petContainerArr[_loc8_].numChildren > 0)
            {
               this.petContainerArr[_loc8_].removeChildAt(0);
            }
            this.setPetView(_loc9_.raceId);
            this.petContainerArr[_loc8_].visible = true;
            _loc8_++;
         }
         param2.apply(null,[_loc3_]);
         _loc8_ = 0;
         for each(_loc10_ in _loc7_)
         {
            _setResPacker.setText("page.info" + _loc8_ + ".info_petname",_loc10_.orgName);
            _loc8_++;
         }
      }
      
      override protected function initListener() : void
      {
         super.initListener();
         clickHelper.regRegexFunc("btnGo_[0-9]",this.onGo);
         if(pagedataComponent != null || pagedataComponent.pagingDataPageComponent != null)
         {
            pagedataComponent.pagingDataPageComponent.addEventListener(PageComponentEvent.ON_PAGE_CHANGE,this.onPageChange);
         }
      }
      
      private function onPageChange(param1:PageComponentEvent) : void
      {
         pagedataComponent.isOverlapCacheDatas = true;
      }
      
      override protected function onReset() : void
      {
         super.onReset();
         this.resetData([]);
      }
      
      override protected function search(param1:*) : void
      {
         var _loc2_:Array = null;
         if(pagedataComponent == null || pagedataComponent.pagingDataPageComponent == null)
         {
            return;
         }
         if(param1 == "")
         {
            this.resetData([]);
            mcSearch.gotoAndStop(1);
         }
         else
         {
            mcSearch.gotoAndStop(2);
            _loc2_ = SceneMatchData.instance.getPetMatchInfoByWords(param1);
            this.resetData(_loc2_);
         }
      }
      
      private function resetData(param1:Array) : void
      {
         var allscenes:Array = param1;
         pagedataComponent.isOverlapCacheDatas = true;
         pagedataComponent.pagingDataPageComponent.setCurrentPage(1);
         pagedataComponent.addGetPageDataByServerFunc(function(param1:Function):void
         {
            onRresh(allscenes,param1);
         });
         pagedataComponent.updateCurPageCommponents();
      }
      
      private function setPetView(param1:int) : void
      {
         var petView:PetIconContainer = null;
         var onLoadPetIcon:Function = null;
         var raceId:int = param1;
         onLoadPetIcon = function(param1:PetIconEvent):void
         {
            var _loc2_:int = tmpRaceIds.indexOf(raceId);
            petView.removeEventListener(PetIconEvent.ON_ICON_LOADED,onLoadPetIcon);
            if(tmpRaceIds.indexOf(param1.faceId) != -1)
            {
               while(petContainerArr[_loc2_].numChildren > 0)
               {
                  petContainerArr[_loc2_].removeChildAt(0);
               }
               petView.scaleX = 0.7;
               petView.scaleY = 0.7;
               petContainerArr[_loc2_].addChild(petView);
            }
         };
         ServiceContainer.instance.tryGetService(IPetIcon,function onGetService(param1:IPetIcon, param2:Object):void
         {
            petView = param1.getPetIcon(raceId,PetIconType.FIGHT,0,0,false);
            petView.name = "pet_" + raceId;
            petView.addEventListener(PetIconEvent.ON_ICON_LOADED,onLoadPetIcon);
            petView.startLoad();
         });
      }
      
      private function onGo(param1:String) : void
      {
         var _loc2_:int = int(param1.split("_")[1]);
         var _loc3_:int = int(this.tmpRaceIds[_loc2_]);
         var _loc4_:IPetCollection = ServiceContainer.getService(IPetCollection);
         _loc4_.goToGetPet(_loc3_);
         HttpCollectClientLogService.collectBigData(28);
      }
      
      override public function dispose() : void
      {
         super.dispose();
         if(pagedataComponent != null && pagedataComponent.pagingDataPageComponent != null)
         {
            pagedataComponent.pagingDataPageComponent.removeEventListener(PageComponentEvent.ON_PAGE_CHANGE,this.onPageChange);
         }
      }
   }
}

