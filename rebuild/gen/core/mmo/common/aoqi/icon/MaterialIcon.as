// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.aoqi.icon
{
   import com.fairygui.GComponent;
   import com.fairygui.GTextField;
   import flash.display.Sprite;
   import mmo.common.DisplayUtil;
   import mmo.common.utils.tips.TipsHelper;
   import mmo.common.utils.tips.TipsManager;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.legend.ILegendItemDefine;
   import mmo.interfaces.legend.ILegendService;
   import mmo.interfaces.material.IMaterialFactory;
   import mmo.interfaces.material.IMaterialService;
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.interfaces.material.MaterialViewContainer;
   import mmo.interfaces.material.legend.ILegendItemService;
   import mmo.interfaces.material.stargod.IStarGodItemService;
   import mmo.interfaces.material.stargod.StarGodItem;
   import mmo.interfaces.material.view.IMaterialViewLoader;
   import mmo.interfaces.pet.data.IPetDictionaryDataService;
   import mmo.interfaces.pet.data.PetDictionaryDataItem;
   import mmo.interfaces.pet.peticon.PetIconContainer;
   import mmo.interfaces.pet.peticon.PetIconType;
   import mmo.loader.CompactDomain;
   import mmo.loader.Loader;
   import mmo.play.globalfunctions.forSvc;
   import mmo.util.emulator.SpriteEmulator;
   
   public class MaterialIcon extends GComponent
   {
      
      private static const PACKAGE_NAME:String = "library_res/icon/materialicon.fui";
      
      private static const RES_NAME:String = "MaterialIcon";
      
      private var _res:GComponent;
      
      private var _materialWidth:Number;
      
      private var _materialType:Number;
      
      private var _materialId:Number;
      
      private var _materialNum:Number;
      
      private var _domain:CompactDomain;
      
      private var _needTips:Boolean;
      
      private var _extraNumStr:String;
      
      private var _needName:Boolean;
      
      public function MaterialIcon(param1:MaterialIconParams)
      {
         super();
         this._materialType = param1.type;
         this._materialId = param1.id;
         this._materialNum = param1.num;
         this._materialWidth = param1.width;
         this._domain = param1.domain;
         this._needTips = param1.needTips;
         this._extraNumStr = param1.extraNumStr;
         this._needName = param1.needName;
         this.load();
      }
      
      public function setMaterialView(param1:Sprite) : void
      {
         var _loc2_:GComponent = this._res.getChild("ic").asCom;
         DisplayUtil.clearContainer(_loc2_,true);
         var _loc3_:SpriteEmulator = new SpriteEmulator(_loc2_);
         _loc3_.addChild(param1);
      }
      
      private function loadMaterialView() : void
      {
         var petIcon:PetIconContainer = null;
         var petDicSvc:IPetDictionaryDataService = null;
         var petDictItem:PetDictionaryDataItem = null;
         var desc:String = null;
         var legendSvc:ILegendService = null;
         var define:ILegendItemDefine = null;
         var iconView:Sprite = null;
         var level:* = undefined;
         var levelDefine:* = undefined;
         var legendItemService:ILegendItemService = null;
         var mvl:IMaterialViewLoader = null;
         var view:Sprite = null;
         var materialFactory:IMaterialFactory = null;
         var materialService:IMaterialService = null;
         var mt:Material = null;
         if(this._materialType == MaterialTypes.TYPE_PET)
         {
            petIcon = new PetIconContainer(this._materialId,PetIconType.FANG,this._materialWidth,this._materialWidth,true);
            if(this._needTips)
            {
               petDicSvc = forSvc(IPetDictionaryDataService);
               petDictItem = petDicSvc.getDataItemByRaceId(this._materialId);
               desc = this._materialNum > 0 ? petDictItem.orgName + "等级" + this._materialNum : petDictItem.orgName;
               TipsManager.getInstance().addComplexTips(petIcon,petDictItem.orgName,desc);
            }
            this.setMaterialView(petIcon);
         }
         else if(MaterialTypes.LEGEND_STONE == this._materialType)
         {
            legendSvc = ServiceContainer.getService(ILegendService);
            define = legendSvc.getItemDefine(this._materialId);
            if(define.levels > 0)
            {
               level = this._materialNum;
               if(level <= 0)
               {
                  level = 1;
               }
               levelDefine = define.levelDefine(level);
               iconView = legendSvc.getStoneIcon(levelDefine,{
                  "iconSize":this._materialWidth,
                  "levelsVisible":false
               });
            }
            else
            {
               legendItemService = ServiceContainer.getService(ILegendItemService);
               if(Boolean(legendItemService))
               {
                  iconView = legendItemService.getView(this._materialId,this._materialWidth,this._materialWidth,true,this._domain.app()) as MaterialViewContainer;
               }
            }
            this.setMaterialView(iconView);
         }
         else
         {
            mvl = forSvc(IMaterialViewLoader);
            view = mvl.getView(this._materialType,this._materialId,0,0,function(param1:MaterialViewContainer):*
            {
               DisplayUtil.middleDisplay(param1,90,90);
            });
            if(this._needTips)
            {
               materialFactory = forSvc(IMaterialFactory);
               materialService = materialFactory.getService(this._materialType);
               mt = materialService.getMaterialById(this._materialId);
               if(Boolean(mt))
               {
                  TipsHelper.addTips_TypeIdNum(view,this._materialType,this._materialId,this._materialNum);
               }
            }
            this.setMaterialView(view);
         }
      }
      
      protected function load() : void
      {
         this._res = Loader.createObject(MaterialIcon.PACKAGE_NAME,MaterialIcon.RES_NAME).asCom;
         addChild(this._res);
         var _loc1_:Number = 1;
         if(this._materialWidth > 0)
         {
            _loc1_ = this._materialWidth / this._res.width;
            this._res.setScale(_loc1_,_loc1_);
         }
         width = this._res.width * _loc1_;
         height = this._res.height * _loc1_;
         this.afterLoad();
      }
      
      private function afterLoad() : void
      {
         var _loc3_:IStarGodItemService = null;
         var _loc4_:IMaterialFactory = null;
         var _loc5_:IMaterialService = null;
         var _loc6_:Material = null;
         if(this._materialType > 0 && this._materialId > 0)
         {
            this.loadMaterialView();
         }
         var _loc1_:GTextField = this._res.getChild("txtNum").asTextField;
         if(Boolean(this._extraNumStr))
         {
            _loc1_.text = this._extraNumStr;
         }
         else if(this._materialNum > 0)
         {
            if(this._materialType == MaterialTypes.TYPE_PET)
            {
               _loc1_.text = "等级" + this._materialNum.toString();
            }
            else if(this._materialType == MaterialTypes.TYPE_STARGOD)
            {
               _loc3_ = ServiceContainer.getService(IStarGodItemService);
               if(_loc3_.getStarGodItemById(this._materialId).quality == StarGodItem.QUALITY_XING_YUAN)
               {
                  _loc1_.text = "x" + this._materialNum.toString();
               }
               else
               {
                  _loc1_.text = "等级" + this._materialNum.toString();
               }
            }
            else
            {
               _loc1_.text = "x" + this._materialNum.toString();
            }
         }
         else
         {
            _loc1_.text = "";
         }
         var _loc2_:GTextField = this._res.getChild("txtName").asTextField;
         if(this._needName)
         {
            _loc2_.visible = true;
            _loc4_ = forSvc(IMaterialFactory);
            _loc5_ = _loc4_.getService(this._materialType);
            _loc6_ = _loc5_.getMaterialById(this._materialId);
            _loc2_.text = _loc6_.name;
         }
         else
         {
            _loc2_.visible = false;
         }
      }
   }
}

