// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.icon
{
   import com.adobe.utils.StringUtil;
   import com.fairygui.GComponent;
   import mmo.common.DisplayUtil;
   import mmo.common.aoqi.packer.SetGResPacker;
   import mmo.common.helper.ActUtil;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.pet.data.IPetDictionaryDataService;
   import mmo.interfaces.pet.data.PetDictionaryDataItem;
   import mmo.loader.CompactDomain;
   import mmo.loader.FGUILoader;
   import mmo.loader.Loader;
   
   public class PetMarkIcon
   {
      
      private static var _domain:CompactDomain;
      
      private static const URL:String = "common/icon/petmark.fui";
      
      private static const CLS_Mark_Icon:String = "PetMarkIconView";
      
      private static const CLS_Mark_Flag:String = "PetMartFlagView";
      
      private static const CLS_Quality_Lv:String = "PetQualityLvView";
      
      private static const CLS_Skin_Quality_Lv:String = "PetSkinQualityLvView";
      
      private static const CLS_Mark_Flag_Formation:String = "PetMartFlagFormationView";
      
      private static const CLS_Mark_Flag_PetInfo:String = "PetMartFlagPetInfoIconView";
      
      public static const QUALITIES_OF_PET:Array = ["A","S","SS","SSS","SP"];
      
      private static const QUALITIES_OF_SKIN:Array = ["良品","精品","珍品","绝品","典藏","圣品","炫彩","焕彩"];
      
      private static var _objCacheResPool:Object = {};
      
      public function PetMarkIcon()
      {
         super();
      }
      
      public static function setMarkIcon(param1:*, param2:int, param3:Number = 1) : void
      {
         if(param1 == null)
         {
            return;
         }
         DisplayUtil.clearContainer(param1);
         var _loc4_:PetDictionaryDataItem = PetMarkIcon.getPetDicDataItem(param2);
         if(_loc4_ == null)
         {
            return;
         }
         var _loc5_:String = PetMarkIcon.CLS_Mark_Icon;
         var _loc6_:Number = Number(PetMarkIcon.getPetMarkStepFrameIndex(_loc4_));
         if(_loc6_ < 0)
         {
            return;
         }
         PetMarkIcon.tryAddIcon(param1,_loc5_,_loc6_,param3);
      }
      
      public static function setMarkFlag(param1:*, param2:int, param3:Number = 1) : void
      {
         if(param1 == null)
         {
            return;
         }
         DisplayUtil.clearContainer(param1);
         var _loc4_:PetDictionaryDataItem = PetMarkIcon.getPetDicDataItem(param2);
         if(_loc4_ == null)
         {
            return;
         }
         var _loc5_:String = PetMarkIcon.CLS_Mark_Flag;
         var _loc6_:Number = Number(PetMarkIcon.getPetMarkStepFrameIndex(_loc4_));
         if(_loc6_ < 0)
         {
            return;
         }
         PetMarkIcon.tryAddIcon(param1,_loc5_,_loc6_,param3);
      }
      
      public static function setMarkFormtionFlag(param1:*, param2:int, param3:Number = 1) : void
      {
         if(param1 == null)
         {
            return;
         }
         DisplayUtil.clearContainer(param1);
         var _loc4_:PetDictionaryDataItem = PetMarkIcon.getPetDicDataItem(param2);
         if(_loc4_ == null)
         {
            return;
         }
         var _loc5_:String = PetMarkIcon.CLS_Mark_Flag_Formation;
         var _loc6_:Number = Number(PetMarkIcon.getPetMarkStepFrameIndex(_loc4_));
         if(_loc6_ < 0)
         {
            return;
         }
         PetMarkIcon.tryAddIcon(param1,_loc5_,_loc6_,param3);
      }
      
      public static function isPetInfoHaveIconFlagData(param1:int) : Boolean
      {
         var _loc2_:PetDictionaryDataItem = PetMarkIcon.getPetDicDataItem(param1);
         if(_loc2_ == null)
         {
            return false;
         }
         var _loc3_:String = _loc2_.iconInfo();
         if(Boolean(StringUtil.isNullOrEmpty(_loc3_)) || _loc3_.indexOf("#") < 0)
         {
            return false;
         }
         return true;
      }
      
      public static function setMarkPetInfoIconFlag(param1:*, param2:int, param3:Number = 1, param4:Boolean = false) : void
      {
         if(param1 == null)
         {
            return;
         }
         DisplayUtil.clearContainer(param1);
         var _loc5_:PetDictionaryDataItem = PetMarkIcon.getPetDicDataItem(param2);
         if(_loc5_ == null)
         {
            return;
         }
         var _loc6_:String = _loc5_.iconInfo();
         if(Boolean(StringUtil.isNullOrEmpty(_loc6_)) || _loc6_.indexOf("#") < 0)
         {
            if(param4)
            {
               setMarkFormtionFlag(param1,param2,param3);
            }
            return;
         }
         var _loc7_:Array = _loc6_.split("#");
         var _loc8_:int = int(_loc7_[0]);
         var _loc9_:int = int(_loc7_[1]);
         var _loc10_:Object = {};
         _loc10_["mcBg"] = _loc8_;
         _loc10_["mcFlag"] = _loc9_;
         var _loc11_:String = PetMarkIcon.CLS_Mark_Flag_PetInfo;
         var _loc12_:Number = 0;
         PetMarkIcon.tryAddIcon(param1,_loc11_,_loc12_,param3,_loc10_);
      }
      
      public static function getMarkPetInfoIconFlag(param1:int) : GComponent
      {
         var _loc2_:GComponent = new GComponent();
         setMarkPetInfoIconFlag(_loc2_,param1);
         return _loc2_;
      }
      
      public static function setPetQualitieIcon(param1:*, param2:int, param3:Number = 1) : void
      {
         var _loc5_:String = null;
         var _loc6_:Number = NaN;
         if(param1 == null)
         {
            return;
         }
         DisplayUtil.clearContainer(param1);
         var _loc4_:PetDictionaryDataItem = PetMarkIcon.getPetDicDataItem(param2);
         if(_loc4_ == null)
         {
            return;
         }
         _loc5_ = PetMarkIcon.CLS_Quality_Lv;
         if(_loc4_.isSkin())
         {
            _loc4_ = PetMarkIcon.getPetDicDataItem(_loc4_.groupRaceId);
         }
         _loc6_ = Number(PetMarkIcon.QUALITIES_OF_PET.indexOf(_loc4_.quality));
         if(_loc6_ < 0)
         {
            return;
         }
         PetMarkIcon.tryAddIcon(param1,_loc5_,_loc6_,param3);
      }
      
      public static function setPetOrSkinQualitieIcon(param1:*, param2:int, param3:Number = 1) : void
      {
         var _loc5_:String = null;
         var _loc6_:Number = NaN;
         if(param1 == null)
         {
            return;
         }
         DisplayUtil.clearContainer(param1);
         var _loc4_:PetDictionaryDataItem = PetMarkIcon.getPetDicDataItem(param2);
         if(_loc4_ == null)
         {
            return;
         }
         if(_loc4_.isSkin())
         {
            _loc5_ = PetMarkIcon.CLS_Skin_Quality_Lv;
            _loc6_ = Number(PetMarkIcon.QUALITIES_OF_SKIN.indexOf(_loc4_.quality));
         }
         else
         {
            _loc5_ = PetMarkIcon.CLS_Quality_Lv;
            _loc6_ = Number(PetMarkIcon.QUALITIES_OF_PET.indexOf(_loc4_.quality));
         }
         if(_loc6_ < 0)
         {
            return;
         }
         PetMarkIcon.tryAddIcon(param1,_loc5_,_loc6_,param3);
      }
      
      private static function tryAddIcon(param1:*, param2:String, param3:int, param4:Number, param5:Object = null) : void
      {
         DisplayUtil.clearContainer(param1);
         var _loc6_:Array = _objCacheResPool[param2];
         if(_loc6_ == null)
         {
            _loc6_ = [];
            _objCacheResPool[param2] = _loc6_;
         }
         if(_loc6_.length > 0)
         {
            setAddIcon(param1,_loc6_.shift(),param3,param4,param5);
            checkAddResPool(_loc6_,param2);
         }
         else
         {
            tryAddResPool(_loc6_,param2,10);
            setAddIcon(param1,_loc6_.shift(),param3,param4,param5);
         }
      }
      
      private static function setAddIcon(param1:*, param2:GComponent, param3:int, param4:Number, param5:Object = null) : void
      {
         var _loc7_:String = null;
         var _loc8_:int = 0;
         if(param1 == null)
         {
            return;
         }
         if(param5 == null)
         {
            param5 = {};
         }
         DisplayUtil.clearContainer(param1);
         param2.setScale(param4,param4);
         var _loc6_:SetGResPacker = new SetGResPacker(param2);
         _loc6_.setFrame(param2,param3 + 1);
         for(_loc7_ in param5)
         {
            _loc8_ = int(param5[_loc7_]);
            _loc6_.setFrame([param2,_loc7_],_loc8_);
         }
         if(param1 instanceof GComponent)
         {
            param1.addChild(param2);
         }
         else
         {
            param1.addChild(param2.displayObject);
         }
      }
      
      private static function checkAddResPool(param1:Array, param2:String) : void
      {
         if(param1.length <= 5)
         {
            tryAddResPool(param1,param2,10);
         }
      }
      
      private static function tryAddResPool(param1:Array, param2:String, param3:int = 1, param4:Function = null) : void
      {
         var _loc5_:GComponent = null;
         var _loc6_:int = 0;
         while(_loc6_ < param3)
         {
            _loc5_ = FGUILoader.createObject(PetMarkIcon.URL,param2) as GComponent;
            param1.push(_loc5_);
            _loc6_++;
         }
         ActUtil.applyCallback(param4);
      }
      
      private static function tryLoadFile(param1:Function) : void
      {
         var callBack:Function = param1;
         if(_domain == null)
         {
            _domain = CompactDomain.getNewTempDomain();
         }
         Loader.load(PetMarkIcon.URL,function():*
         {
            ActUtil.applyCallback(callBack);
         },null,Loader.FUI,_domain);
      }
      
      private static function getPetDicDataItem(param1:Number) : PetDictionaryDataItem
      {
         var _loc2_:IPetDictionaryDataService = ServiceContainer.getService(IPetDictionaryDataService);
         return _loc2_.getDataItemByRaceId(param1 % 10000);
      }
      
      private static function getPetMarkStepFrameIndex(param1:PetDictionaryDataItem) : Number
      {
         var _loc2_:Number = -1;
         if(param1.isLingChu())
         {
            _loc2_ = 8;
         }
         else if(param1.isShenYun())
         {
            _loc2_ = 7;
         }
         else if(param1.isXingJi())
         {
            _loc2_ = 6;
         }
         else if(param1.isQiYuan())
         {
            _loc2_ = 5;
         }
         else if(param1.isTianQi())
         {
            _loc2_ = 4;
         }
         else if(param1.isLegend())
         {
            _loc2_ = 3;
         }
         else if(param1.isSuperGodPet())
         {
            _loc2_ = 2;
         }
         else if(param1.isGodJob())
         {
            _loc2_ = 1;
         }
         else
         {
            _loc2_ = 0;
         }
         return _loc2_;
      }
   }
}

