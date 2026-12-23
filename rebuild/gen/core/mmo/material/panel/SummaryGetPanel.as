// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.panel
{
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.text.TextField;
   import mmo.common.DisplayUtil;
   import mmo.common.utils.tips.TipsManager;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.antiaddiction.IAntiAddiction;
   import mmo.interfaces.equipment4pet.EInfo;
   import mmo.interfaces.equipment4pet.Equipment4Pet;
   import mmo.interfaces.equipment4pet.IEquipment4PetService;
   import mmo.interfaces.material.IMaterialFactory;
   import mmo.interfaces.material.IMaterialService;
   import mmo.interfaces.material.MaterialCommonData;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.interfaces.material.view.IMaterialViewLoader;
   import mmo.interfaces.pet.data.IPetDictionaryDataService;
   import mmo.interfaces.pet.peticon.IPetIcon;
   import mmo.interfaces.pet.peticon.PetIconContainer;
   import mmo.interfaces.pet.peticon.PetIconType;
   import mmo.material.panel.specialcommondata.LegendStoneCommonData;
   import mmo.material.panel.specialcommondata.StarGodCommonData;
   import mmo.material.panel.specialcommondata.SummaryCommonData;
   import mmo.material.panel.strategy.NoViewStrategy;
   import mmo.material.panel.strategy.SummaryShowStrategy;
   import mmo.util.component.page.PageComponent;
   import mmo.util.component.page.PageComponentEvent;
   
   public class SummaryGetPanel extends MaterialPanelBase
   {
      
      private static const PER_PAGE_MAX_NUM:int = 10;
      
      private var _pageComponent:PageComponent;
      
      private var _commonData:SummaryCommonData;
      
      private var _spMaterialVec:Vector.<Sprite> = new Vector.<Sprite>();
      
      private var _petDictionaryData:IPetDictionaryDataService = ServiceContainer.getService(IPetDictionaryDataService);
      
      private var _materialFactory:IMaterialFactory = ServiceContainer.getService(IMaterialFactory);
      
      private var _materialViewLoader:IMaterialViewLoader = ServiceContainer.getService(IMaterialViewLoader);
      
      private var _petIconService:IPetIcon;
      
      private var _equipment4PetService:IEquipment4PetService;
      
      public function SummaryGetPanel()
      {
         super(new NoViewStrategy(),new SummaryShowStrategy());
      }
      
      override protected function initPanel() : void
      {
         this._commonData = this.data.commonData as SummaryCommonData;
         this.tryGetServices();
         this.content.addEventListener(Event.REMOVED_FROM_STAGE,this.onRemovedFromStage);
      }
      
      private function tryGetServices() : void
      {
         var SERVICE_NUM:int = 0;
         var semaphore:int = 0;
         SERVICE_NUM = 2;
         semaphore = 0;
         var callBack:Function = function():void
         {
            ++semaphore;
            if(semaphore >= SERVICE_NUM)
            {
               initComponents();
            }
         };
         this.tryGetPetIconService(callBack);
         this.tryGetEquipment4PetService(callBack);
      }
      
      private function initComponents() : void
      {
         var _loc1_:int = 0;
         var _loc2_:Array = null;
         if(this._commonData.data.length > 5)
         {
            _loc1_ = PER_PAGE_MAX_NUM;
            this.content.gotoAndStop(content.totalFrames);
            this._pageComponent = new PageComponent(this._commonData.data,PER_PAGE_MAX_NUM,content["btnPrev"],content["btnNext"],content["txtPage"]);
            this._pageComponent.addEventListener(PageComponentEvent.ON_PAGE_CHANGE,this.onPageChange);
            _loc2_ = this._pageComponent.getCurrentPageData();
         }
         else
         {
            _loc1_ = int(this._commonData.data.length);
            this.content.gotoAndStop(this._commonData.data.length);
            _loc2_ = this._commonData.data;
         }
         var _loc3_:int = 0;
         while(_loc3_ < _loc1_)
         {
            this._spMaterialVec.push(content["spMaterial" + _loc3_]);
            _loc3_++;
         }
         this.upadtePage(_loc2_);
         var _loc4_:MovieClip = content["mcAntiAddictinTips"];
         var _loc5_:IAntiAddiction = ServiceContainer.getService(IAntiAddiction);
         if(_loc5_.getAvailableTime() <= 0)
         {
            _loc4_.gotoAndStop(2);
         }
         else if(_loc5_.isOverHalfTime())
         {
            _loc4_.gotoAndStop(1);
         }
         else
         {
            DisplayUtil.stopAndRemove(_loc4_);
         }
      }
      
      private function onRemovedFromStage(param1:Event) : void
      {
         this.content.removeEventListener(Event.REMOVED_FROM_STAGE,this.onRemovedFromStage);
         if(this._pageComponent != null)
         {
            this._pageComponent.removeEventListener(PageComponentEvent.ON_PAGE_CHANGE,this.onPageChange);
            this._pageComponent.disposeComponent();
            this._pageComponent = null;
         }
      }
      
      private function upadtePage(param1:Array) : void
      {
         var _loc3_:TextField = null;
         var _loc4_:Sprite = null;
         var _loc5_:MovieClip = null;
         var _loc6_:MaterialCommonData = null;
         var _loc7_:String = null;
         var _loc8_:String = null;
         var _loc9_:PetIconContainer = null;
         var _loc10_:Sprite = null;
         var _loc11_:IMaterialService = null;
         var _loc12_:String = null;
         var _loc13_:String = null;
         var _loc14_:EInfo = null;
         var _loc15_:int = 0;
         var _loc16_:String = null;
         var _loc2_:int = 0;
         while(_loc2_ < this._spMaterialVec.length)
         {
            if(_loc2_ < param1.length)
            {
               this._spMaterialVec[_loc2_].visible = true;
               _loc3_ = this._spMaterialVec[_loc2_]["txtNum"];
               _loc4_ = this._spMaterialVec[_loc2_]["container"];
               _loc5_ = this._spMaterialVec[_loc2_]["mcEquipmentQuality"];
               _loc4_.mouseChildren = false;
               DisplayUtil.clearContainer(_loc4_);
               TipsManager.getInstance().removeTips(_loc4_);
               _loc5_.visible = false;
               _loc6_ = param1[_loc2_];
               if(_loc6_.type == MaterialTypes.TYPE_PET)
               {
                  _loc7_ = this._petDictionaryData.getDataItemByRaceId(_loc6_.id).orgName;
                  _loc8_ = _loc6_.reserve1 + "级" + _loc7_;
                  _loc3_.text = "x1";
                  _loc9_ = this._petIconService.getPetIcon(_loc6_.id,PetIconType.SMALL);
                  _loc9_.x = 33;
                  _loc9_.y = 63;
                  _loc4_.addChild(_loc9_);
                  TipsManager.getInstance().addComplexTips(_loc4_,_loc7_,_loc8_);
               }
               else if(_loc6_.type == MaterialTypes.LEGEND_STONE)
               {
                  _loc10_ = LegendStoneCommonData(_loc6_).getIcon();
                  _loc3_.text = "x" + _loc6_.num;
                  _loc10_.x = 32;
                  _loc10_.y = 32;
                  _loc10_.scaleX = 0.5;
                  _loc10_.scaleY = 0.5;
                  _loc4_.addChild(_loc10_);
                  TipsManager.getInstance().addCustomTips(_loc4_,LegendStoneCommonData(_loc6_).getTips());
               }
               else
               {
                  _loc11_ = this._materialFactory.getService(_loc6_.type);
                  if(_loc6_.type == MaterialTypes.EQUIPMENT4PET_ITEM)
                  {
                     _loc5_.visible = true;
                     _loc12_ = _loc11_.getMaterialById(_loc6_.id).name;
                     _loc14_ = this._equipment4PetService.getEquipmentInfoByDefineId(_loc6_.id);
                     _loc15_ = int(_loc6_.reserve1);
                     _loc16_ = "";
                     if(_loc14_.isExpItem())
                     {
                        _loc13_ = _loc14_.name + "（" + _loc14_.getContentDesc(_loc15_) + ")";
                     }
                     else
                     {
                        _loc16_ += _loc15_.toString() + "星";
                        _loc13_ = "【" + _loc16_ + "】" + _loc12_;
                     }
                     _loc5_.gotoAndStop(1);
                     DisplayUtil.clearContainer(_loc5_);
                     this._equipment4PetService.addQualityByEquipment(new Equipment4Pet(-1,_loc6_.id,0,_loc15_),_loc5_);
                     _loc3_.text = "x1";
                     TipsManager.getInstance().addComplexTips(_loc4_,_loc12_,_loc13_);
                  }
                  else if(_loc6_.type == MaterialTypes.RIDE_PET_CARD)
                  {
                     _loc12_ = _loc11_.getMaterialById(_loc6_.id).name;
                     _loc13_ = _loc11_.getMaterialById(_loc6_.id).description;
                     _loc3_.text = "x1";
                     TipsManager.getInstance().addComplexTips(_loc4_,_loc12_,_loc13_);
                  }
                  else
                  {
                     _loc12_ = _loc11_.getMaterialById(_loc6_.id).name;
                     _loc13_ = _loc11_.getMaterialById(_loc6_.id).description;
                     if(_loc6_ is StarGodCommonData)
                     {
                     }
                     _loc3_.text = "x" + _loc6_.num;
                     TipsManager.getInstance().addComplexTips(_loc4_,_loc12_,_loc13_);
                  }
                  this.getMaterialView(_loc4_,_loc6_);
               }
            }
            else
            {
               this._spMaterialVec[_loc2_].visible = false;
            }
            _loc2_++;
         }
      }
      
      private function onPageChange(param1:PageComponentEvent) : void
      {
         this.upadtePage(this._pageComponent.getCurrentPageData());
      }
      
      private function tryGetPetIconService(param1:Function) : void
      {
         var callBack:Function = param1;
         ServiceContainer.instance.tryGetService(IPetIcon,function(param1:IPetIcon, param2:Object):void
         {
            _petIconService = param1;
            callBack.apply();
         });
      }
      
      private function tryGetEquipment4PetService(param1:Function) : void
      {
         var callBack:Function = param1;
         ServiceContainer.instance.tryGetService(IEquipment4PetService,function(param1:IEquipment4PetService, param2:Object):void
         {
            _equipment4PetService = param1;
            callBack.apply();
         });
      }
      
      private function getMaterialView(param1:Sprite, param2:MaterialCommonData) : void
      {
         var MAX_SIZE:int = 0;
         var MIN_SIZE:int = 0;
         var container:Sprite = param1;
         var data:MaterialCommonData = param2;
         MAX_SIZE = 65;
         MIN_SIZE = 40;
         var materialId:int = int(data.id);
         this._materialViewLoader.getView(data.type,materialId,0,0,function(param1:DisplayObject):void
         {
            container.addChild(param1);
            if(data.type == MaterialTypes.EQUIPMENT4PET_ITEM)
            {
               param1.x = 32;
               param1.y = 31;
            }
            else
            {
               if(param1.width > MAX_SIZE || param1.height > MAX_SIZE)
               {
                  DisplayUtil.scaleDisplay(param1,MAX_SIZE,MAX_SIZE,true);
               }
               else if(param1.width < MIN_SIZE && param1.height < MIN_SIZE)
               {
                  DisplayUtil.scaleDisplay(param1,MIN_SIZE,MIN_SIZE,true);
               }
               DisplayUtil.middleDisplay(param1,MAX_SIZE,MAX_SIZE);
            }
         });
      }
   }
}

