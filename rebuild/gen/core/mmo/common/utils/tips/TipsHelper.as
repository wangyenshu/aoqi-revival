// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.tips
{
   import com.fairygui.GComponent;
   import com.fairygui.GImage;
   import flash.display.DisplayObjectContainer;
   import flash.display.InteractiveObject;
   import flash.display.MovieClip;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.battleconfig.IBattleConfig;
   import mmo.interfaces.battleconfig.define.SkillDefine;
   import mmo.interfaces.equipment4pet.EInfo;
   import mmo.interfaces.equipment4pet.IEquipment4PetService;
   import mmo.interfaces.league.ILeagueService;
   import mmo.interfaces.legend.ILegendItemDefine;
   import mmo.interfaces.legend.ILegendService;
   import mmo.interfaces.material.IMaterialFactory;
   import mmo.interfaces.material.IMaterialService;
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialCommonData;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.interfaces.material.UserMaterial;
   import mmo.interfaces.material.money.IMoneyService;
   import mmo.interfaces.material.money.MoneyType;
   import mmo.interfaces.material.petexppool.IPetExpPoolService;
   import mmo.interfaces.pet.data.IPetDictionaryDataService;
   import mmo.interfaces.pet.data.PetDictionaryDataItem;
   import mmo.play.globalfunctions.forSvc;
   
   public class TipsHelper
   {
      
      public static const DefaultNamePre:String = "mcMaterial_";
      
      public static const LabelTipsPre:String = "spLabelTips";
      
      private static const ClothesIdFixCharPre:String = "$";
      
      private static const ClothesIdFixCharTarget:String = ";";
      
      public function TipsHelper()
      {
         super();
      }
      
      public static function addMultiContainerMaterialsTips(param1:Array, param2:Boolean = false, param3:String = "mcMaterial_") : void
      {
         var _loc5_:* = undefined;
         var _loc4_:int = 0;
         while(_loc4_ < param1.length)
         {
            _loc5_ = param1[_loc4_];
            addSingleConainerMaterialsTips(_loc5_,param2,param3);
            _loc4_++;
         }
      }
      
      public static function addSingleConainerMaterialsTips(param1:*, param2:Boolean = false, param3:String = "mcMaterial_", param4:Boolean = false) : void
      {
         var _loc6_:* = undefined;
         var _loc7_:String = null;
         var _loc5_:int = 0;
         while(_loc5_ < getNumChildren(param1))
         {
            _loc6_ = getChildAt(param1,_loc5_);
            if(_loc6_ != null)
            {
               if(_loc6_.name.indexOf(param3) == 0)
               {
                  addMaterialsTips(_loc6_,_loc6_.name,param2);
               }
               else if(_loc6_.name.indexOf(LabelTipsPre) == 0)
               {
                  if(_loc6_ is MovieClip)
                  {
                     _loc7_ = MovieClip(_loc6_).currentLabel;
                     _loc7_ && TipsManager.getInstance().addTips(_loc6_,_loc7_);
                  }
                  else if(_loc6_ is GComponent)
                  {
                     TipsManager.getInstance().addTips(_loc6_,_loc6_.name.split("_")[1]);
                  }
               }
               if(param4 && _loc6_ is DisplayObjectContainer || _loc6_ is GComponent)
               {
                  addSingleConainerMaterialsTips(_loc6_,param2,param3,param4);
               }
            }
            _loc5_++;
         }
      }
      
      public static function addMaterialsTips(param1:*, param2:String, param3:Boolean = true) : void
      {
         var _loc8_:int = 0;
         if(param1 is GImage)
         {
            return;
         }
         var _loc4_:Array = param2.split("_");
         if(_loc4_.length == 2)
         {
            TipsManager.getInstance().removeTips(param1);
            TipsManager.getInstance().addTips(param1,_loc4_[1]);
            return;
         }
         var _loc5_:int = parseInt(_loc4_[1]);
         var _loc6_:int = parseInt(_loc4_[2]);
         var _loc7_:int = _loc4_.length >= 4 ? int(parseInt(_loc4_[3])) : -1;
         if(_loc5_ == MaterialTypes.CLOTHES)
         {
            _loc8_ = 0;
            if(_loc4_[3] == "s")
            {
               _loc8_ = -1;
            }
            else if(_loc4_[3] == "b")
            {
               _loc8_ = 1;
            }
            addClothesMaterialTips(param1,_loc4_[2],_loc8_);
            return;
         }
         addTips_TypeIdNum(param1,_loc5_,_loc6_,_loc7_,param3);
      }
      
      public static function addTips_MaterialCommonData(param1:*, param2:MaterialCommonData, param3:Boolean = true) : void
      {
         addTips_TypeIdNum(param1,param2.type,param2.id,param2.is4Elements() ? int(param2.reserve1) : int(param2.num),param3);
      }
      
      public static function addTips_TypeIdNumString(param1:InteractiveObject, param2:String, param3:Boolean = true, param4:String = "_") : void
      {
         var _loc5_:Array = param2.split(param4);
         var _loc6_:int = parseInt(_loc5_[0]);
         var _loc7_:int = parseInt(_loc5_[1]);
         var _loc8_:int = _loc5_.length >= 3 ? int(parseInt(_loc5_[2])) : -1;
         addTips_TypeIdNum(param1,_loc6_,_loc7_,_loc8_,param3);
      }
      
      public static function addTips_TypeIdNum(param1:*, param2:int, param3:int, param4:int = -1, param5:Boolean = true) : void
      {
         if(param1 == null)
         {
            return;
         }
         TipsManager.getInstance().removeTips(param1);
         if(param2 == MaterialTypes.TYPE_PET)
         {
            addPetMaterialTips(param1,param3,param4,param5);
            return;
         }
         if(param2 == MaterialTypes.EQUIPMENT4PET_ITEM)
         {
            addEquipmentMaterialTips(param1,param3,param4,param5);
            return;
         }
         if(param2 == MaterialTypes.LEGEND_STONE)
         {
            addLegendStoneMaterialTips(param1,param3,param4,param5);
            return;
         }
         if(param2 == MaterialTypes.CLOTHES)
         {
            addClothesMaterialTips(param1,param3.toString());
            return;
         }
         if(param2 == MaterialTypes.BATTLE_LOADING_STYLE)
         {
            addBattleLoadingStyleMaterialTips(param1,param3,param5);
            return;
         }
         if(param2 == MaterialTypes.NICKNAMECARD)
         {
            TipsManager.getInstance().addNickNameCardTips(param1,param3);
            return;
         }
         if(param2 == MaterialTypes.CHAT_BUBBLE)
         {
            TipsManager.getInstance().addChatBubbleTips(param1,param3);
            return;
         }
         addNormal(param1,param2,param3,param4,param5);
      }
      
      public static function addNormal(param1:*, param2:int, param3:int, param4:int, param5:Boolean) : void
      {
         var material:Material;
         var tipsStr:String;
         var service:IMaterialService = null;
         var target:* = param1;
         var type:int = param2;
         var id:int = param3;
         var num:int = param4;
         var isAddDescription:Boolean = param5;
         var mf:IMaterialFactory = ServiceContainer.getService("MaterialFactory") as IMaterialFactory;
         service = mf.getService(type);
         if(service == null)
         {
            throw new Error("addTipsByTypeId 的类型配置错误[" + type + "_" + id + "]");
         }
         material = service.getMaterialById(id);
         if(material == null)
         {
            throw new Error("addTipsByTypeId 的id配置错误[" + type + "_" + id + "]");
         }
         tipsStr = service.getMaterialById(id).name;
         if(num > 0)
         {
            tipsStr += "*" + num.toString();
         }
         if(isAddDescription)
         {
            TipsManager.getInstance().addComplexTips(target,tipsStr,function():String
            {
               var _loc1_:String = service.getMaterialById(id).description;
               var _loc2_:Number = getQuantity(service,type,id);
               if(_loc2_ == -1)
               {
                  return _loc1_;
               }
               return "<font color=\"#FFFF00\">已拥有：" + _loc2_ + "</font>\n" + _loc1_;
            });
         }
         else
         {
            TipsManager.getInstance().addTips(target,tipsStr);
         }
      }
      
      private static function getQuantity(param1:IMaterialService, param2:int, param3:int) : Number
      {
         var userMaterial:UserMaterial;
         var leagueSvc:ILeagueService = null;
         var service:IMaterialService = param1;
         var type:int = param2;
         var id:int = param3;
         if(type == MaterialTypes.TYPE_EXP)
         {
            return IPetExpPoolService(service).getMyExp();
         }
         if(type == MaterialTypes.MONEY && id == MoneyType.DIAMOND)
         {
            return (service as IMoneyService).getMoneyByMoneytpye(MoneyType.DIAMOND);
         }
         if(type == MaterialTypes.LEAGUE_ITEM && id == 1)
         {
            try
            {
               leagueSvc = forSvc(ILeagueService);
               if(leagueSvc.myMemberInfo != null)
               {
                  return leagueSvc.myMemberInfo.contributionCoin;
               }
            }
            catch(e:*)
            {
               return -1;
            }
         }
         userMaterial = service.getMyMaterialById(id);
         return userMaterial == null ? 0 : Number(userMaterial.quantity);
      }
      
      public static function getMaterialsName(param1:int, param2:int) : String
      {
         var _loc6_:IPetDictionaryDataService = null;
         var _loc7_:PetDictionaryDataItem = null;
         if(param1 == MaterialTypes.TYPE_PET)
         {
            _loc6_ = ServiceContainer.getService(IPetDictionaryDataService) as IPetDictionaryDataService;
            _loc7_ = _loc6_.getDataItemByRaceId(param2);
            return _loc7_.orgName;
         }
         var _loc3_:IMaterialFactory = ServiceContainer.getService("MaterialFactory") as IMaterialFactory;
         var _loc4_:IMaterialService = _loc3_.getService(param1);
         if(_loc4_ == null)
         {
            throw new Error("getMaterialsName的类型配置错误: " + param1);
         }
         var _loc5_:Material = _loc4_.getMaterialById(param2);
         if(_loc5_ == null)
         {
            throw new Error("getMaterialsName的id配置错误: " + param2);
         }
         return _loc4_.getMaterialById(param2).name;
      }
      
      private static function addPetMaterialTips(param1:*, param2:int, param3:int = -1, param4:Boolean = true) : void
      {
         if(param1 == null)
         {
            return;
         }
         TipsManager.getInstance().removeTips(param1);
         var _loc5_:IPetDictionaryDataService = ServiceContainer.getService(IPetDictionaryDataService) as IPetDictionaryDataService;
         var _loc6_:PetDictionaryDataItem = _loc5_.getDataItemByRaceId(param2);
         var _loc7_:String = _loc6_.orgName;
         if(param3 > 0)
         {
            _loc7_ += param3.toString() + "级";
         }
         if(param4)
         {
            TipsManager.getInstance().addComplexTips(param1,_loc7_,_loc7_);
         }
         else
         {
            TipsManager.getInstance().addTips(param1,_loc7_);
         }
      }
      
      private static function addEquipmentMaterialTips(param1:*, param2:int, param3:int = -1, param4:Boolean = true) : void
      {
         var target:* = param1;
         var id:int = param2;
         var level:int = param3;
         var isAddDescription:Boolean = param4;
         if(target == null)
         {
            return;
         }
         level = level == -1 ? 6 : level;
         TipsManager.getInstance().removeTips(target);
         ServiceContainer.tryGetService(IEquipment4PetService,function(param1:IEquipment4PetService, param2:Object):void
         {
            var _loc3_:EInfo = param1.getEquipmentInfoByDefineId(id);
            var _loc4_:String = "";
            if(_loc3_.isExpItem())
            {
               _loc4_ += _loc3_.name + "（" + _loc3_.getContentDesc(level) + ")";
            }
            else
            {
               if(level != 0)
               {
                  _loc4_ += level.toString() + "星";
               }
               _loc4_ += _loc3_.name;
            }
            if(target == null)
            {
               return;
            }
            if(isAddDescription)
            {
               TipsManager.getInstance().addComplexTips(target,_loc4_,_loc4_);
            }
            else
            {
               TipsManager.getInstance().addTips(target,_loc4_);
            }
         });
      }
      
      private static function addClothesMaterialTips(param1:*, param2:String, param3:int = 0) : void
      {
         var _loc4_:Array = null;
         if(param2.indexOf(ClothesIdFixCharPre) >= 0)
         {
            _loc4_ = param2.split(ClothesIdFixCharPre);
            param2 = _loc4_.join(ClothesIdFixCharTarget);
         }
         TipsManager.getInstance().addClothesTips(param1,param2,null,false,false,false,true,param3);
      }
      
      private static function addLegendStoneMaterialTips(param1:*, param2:int, param3:int = -1, param4:Boolean = true) : void
      {
         var _loc5_:ILegendService = ServiceContainer.getService(ILegendService);
         var _loc6_:ILegendItemDefine = _loc5_.getItemDefine(param2);
         if(param4)
         {
            if(param3 == -1)
            {
               TipsManager.getInstance().addCustomTips(param1,_loc5_.getItemTips(_loc6_));
            }
            else
            {
               TipsManager.getInstance().addCustomTips(param1,_loc5_.getItemTips(_loc6_.levelDefine(param3)));
            }
         }
         else if(param3 == -1)
         {
            TipsManager.getInstance().addTips(param1,_loc6_.name);
         }
         else
         {
            TipsManager.getInstance().addTips(param1,_loc6_.levelDefine(param3).name);
         }
      }
      
      private static function addBattleLoadingStyleMaterialTips(param1:*, param2:int, param3:Boolean = true) : void
      {
         if(param3)
         {
            TipsManager.getInstance().addBattleLoadingStyleTips(param1,param2);
         }
      }
      
      public static function addSkillTipsInContainer(param1:*, param2:String = "mcSkillTip_") : void
      {
         var _loc4_:* = undefined;
         var _loc3_:int = 0;
         while(_loc3_ < getNumChildren(param1))
         {
            _loc4_ = getChildAt(param1,_loc3_);
            if(_loc4_ != null)
            {
               if(Boolean(_loc4_.name.match(param2 + "([0-9])*")))
               {
                  addSkillDefineTips(_loc4_);
               }
            }
            _loc3_++;
         }
      }
      
      public static function addSkillDefineTips(param1:*, param2:int = -1) : void
      {
         var skillTarget:* = param1;
         var skillId:int = param2;
         if(skillTarget == null)
         {
            throw new Error("error:[TipsHelper addSkillDefineTips] skillTarget不能为空");
         }
         TipsManager.getInstance().removeTips(skillTarget);
         ServiceContainer.tryGetService(IBattleConfig,function(param1:IBattleConfig, param2:Object):void
         {
            if(skillId < 0)
            {
               skillId = parseInt(skillTarget.name.split("_")[1]);
            }
            var _loc3_:SkillDefine = param1.getSkillDefineById(skillId);
            TipsManager.getInstance().addComplexTips(skillTarget,_loc3_.name,_loc3_.description);
         });
      }
      
      public static function addNormalTips(param1:*, param2:Object, param3:String = "mcTip_") : void
      {
         var _loc6_:* = undefined;
         var _loc7_:Array = null;
         var _loc8_:String = null;
         var _loc4_:int = getNumChildren(param1);
         var _loc5_:int = 0;
         while(_loc5_ < _loc4_)
         {
            _loc6_ = getChildAt(param1,_loc5_);
            if(_loc6_ != null)
            {
               if(_loc6_.name.indexOf(param3) >= 0)
               {
                  TipsManager.getInstance().removeTips(_loc6_);
                  _loc7_ = _loc6_.name.split("_");
                  _loc8_ = _loc7_[1];
                  TipsManager.getInstance().addTips(_loc6_,param2[_loc8_]);
               }
            }
            _loc5_++;
         }
      }
      
      private static function getNumChildren(param1:*) : int
      {
         if(param1 is DisplayObjectContainer)
         {
            return (param1 as DisplayObjectContainer).numChildren;
         }
         if(param1 is GComponent)
         {
            return (param1 as GComponent).numChildren;
         }
         return -1;
      }
      
      private static function getChildAt(param1:*, param2:int) : *
      {
         if(param1 is DisplayObjectContainer)
         {
            return (param1 as DisplayObjectContainer).getChildAt(param2);
         }
         if(param1 is GComponent)
         {
            return (param1 as GComponent).getChildAt(param2);
         }
         return null;
      }
      
      public static function addConainerSingleTips(param1:*, param2:String = "btnPetInfo_", param3:String = "精灵解析", param4:Boolean = false) : void
      {
         var _loc6_:* = undefined;
         var _loc5_:int = 0;
         while(_loc5_ < getNumChildren(param1))
         {
            _loc6_ = getChildAt(param1,_loc5_);
            if(_loc6_ != null)
            {
               if(_loc6_.name.indexOf(param2) == 0)
               {
                  TipsManager.getInstance().addTips(_loc6_,param3);
               }
               if(param4 && _loc6_ is DisplayObjectContainer || _loc6_ is GComponent)
               {
                  addConainerSingleTips(_loc6_,param2,param3,param4);
               }
            }
            _loc5_++;
         }
      }
   }
}

