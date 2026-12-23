// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.clothes
{
   import com.adobe.utils.StringUtil;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.system.ApplicationDomain;
   import flash.utils.Dictionary;
   import flash.utils.getDefinitionByName;
   import mmo.common.Loading;
   import mmo.common.dialog.NewDialog;
   import mmo.common.dialog.NewDialogWithCallback;
   import mmo.common.shareobject.SharedObjectManager;
   import mmo.common.user.UserInfo;
   import mmo.framework.comm.SocketClient;
   import mmo.framework.comm.SocketClientEvent;
   import mmo.interfaces.IInitService;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.avatar.SkinPosInfo;
   import mmo.interfaces.avatar.skininfo.SkinInfoFactory;
   import mmo.interfaces.material.AbstractMaterialService;
   import mmo.interfaces.material.IGetMaterialDataService;
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.interfaces.material.MaterialViewContainer;
   import mmo.interfaces.material.ResultConst;
   import mmo.interfaces.material.UserMaterial;
   import mmo.interfaces.material.clothes.AvatarInfo;
   import mmo.interfaces.material.clothes.AvatarInfoUtils;
   import mmo.interfaces.material.clothes.ClothAvatarTypes;
   import mmo.interfaces.material.clothes.Clothes;
   import mmo.interfaces.material.clothes.ClothesModelType;
   import mmo.interfaces.material.clothes.ClothesParts;
   import mmo.interfaces.material.clothes.ClothesPositionMap;
   import mmo.interfaces.material.clothes.ClothesServiceEvent;
   import mmo.interfaces.material.clothes.ClothesSideTypes;
   import mmo.interfaces.material.clothes.ClothesSuit;
   import mmo.interfaces.material.clothes.CustomizeSuitInfo;
   import mmo.interfaces.material.clothes.IClothesService;
   import mmo.interfaces.material.clothes.UserClothes;
   import mmo.interfaces.user.IUserNameManager;
   import mmo.material.client.MaterialClient;
   import mmo.socketserver.data.User;
   
   public class ClothesService extends AbstractMaterialService implements IClothesService, IInitService
   {
      
      public static const MAX_MODEL_TYPE_NUM:int = 2;
      
      public static const MAX_CUSTOMIZE_SUIT_NUM:int = 6;
      
      private static const USER_VAR_KEY:String = "avatar";
      
      private var _clothesDataByNo:Object;
      
      private var _clothesPartsData:Object;
      
      private var _suitData:Object;
      
      private var _mySuitData:Object;
      
      private var _myAvatarInfoList:Vector.<AvatarInfo>;
      
      private var _customizeSuitId:int;
      
      private var _customizeSuitInfoList:Vector.<CustomizeSuitInfo>;
      
      private var _curModelType:int = 0;
      
      private var _otherAvatarInfos:Object = {};
      
      public function ClothesService()
      {
         var _loc7_:Array = null;
         var _loc8_:Clothes = null;
         var _loc9_:Clothes = null;
         var _loc10_:Class = null;
         var _loc11_:Class = null;
         var _loc12_:Clothes = null;
         var _loc13_:ClothesParts = null;
         var _loc14_:ClothesSuit = null;
         super();
         var _loc1_:Class = getDefinitionByName("mmo.materialdata.ClothesData") as Class;
         var _loc2_:Class = getDefinitionByName("mmo.materialdata.ClothesPartsDatas") as Class;
         var _loc3_:Dictionary = null;
         var _loc4_:Object = null;
         var _loc5_:Object = null;
         if(ApplicationDomain.currentDomain.hasDefinition("mmo.materialdata.update.ClothesData_Update"))
         {
            _loc10_ = getDefinitionByName("mmo.materialdata.update.ClothesData_Update") as Class;
            _loc3_ = _loc10_["data"];
            _loc4_ = _loc10_["suit"];
         }
         if(ApplicationDomain.currentDomain.hasDefinition("mmo.materialdata.update.ClothesPartsDatas_Update"))
         {
            _loc11_ = getDefinitionByName("mmo.materialdata.update.ClothesPartsDatas_Update") as Class;
            _loc5_ = _loc11_["data"];
         }
         var _loc6_:Object = _loc2_["data"];
         this.materialsMap = _loc1_["data"];
         for each(_loc8_ in this.materialsMap)
         {
            if(_loc3_ != null && _loc3_[_loc8_.clothesId] != null)
            {
               _loc8_ = _loc3_[_loc8_.clothesId];
               delete _loc3_[_loc8_.clothesId];
               this.materialsMap[_loc8_.clothesId] = _loc8_;
            }
            if(_loc5_ != null && _loc5_[_loc8_.clothesId] != null)
            {
               _loc7_ = _loc5_[_loc8_.clothesId];
            }
            else if(_loc6_ != null && _loc6_[_loc8_.clothesId] != null)
            {
               _loc7_ = _loc6_[_loc8_.clothesId];
            }
            else
            {
               _loc7_ = this.getDefaultPartsDataById(_loc8_.clothesId);
            }
            this.initPart(_loc8_,_loc7_);
         }
         if(_loc3_ != null)
         {
            for each(_loc12_ in _loc3_)
            {
               this.materialsMap[_loc12_.clothesId] = _loc12_;
               if(_loc5_[_loc12_.clothesId] != null)
               {
                  _loc7_ = _loc5_[_loc12_.clothesId];
               }
               else if(_loc6_[_loc12_.clothesId] != null)
               {
                  _loc7_ = _loc6_[_loc12_.clothesId];
               }
               else
               {
                  _loc7_ = this.getDefaultPartsDataById(_loc12_.clothesId);
               }
               this.initPart(_loc12_,_loc7_);
            }
         }
         this._clothesPartsData = {};
         this._clothesDataByNo = {};
         loop2:
         for each(_loc9_ in this.materialsMap)
         {
            var _loc17_:int = 0;
            var _loc18_:* = _loc9_.parts;
            loop3:
            while(true)
            {
               for each(_loc13_ in _loc18_)
               {
                  if(this._clothesPartsData[_loc13_.clothesNo] != null)
                  {
                     break loop3;
                  }
                  this._clothesDataByNo[_loc13_.clothesNo] = _loc9_;
                  this._clothesPartsData[_loc13_.clothesNo] = _loc13_;
               }
               continue loop2;
            }
            throw new Error("重复的衣服编号: " + _loc13_.clothesNo + " !!");
         }
         this._suitData = _loc1_["suit"];
         if(_loc4_ != null)
         {
            for each(_loc14_ in _loc4_)
            {
               this._suitData[_loc14_.suitId] = _loc14_;
            }
         }
      }
      
      private function getDefaultPartsDataById(param1:int) : Array
      {
         var _loc6_:int = 0;
         var _loc7_:Array = null;
         var _loc8_:int = 0;
         var _loc2_:Array = [];
         var _loc3_:Array = [];
         var _loc4_:String = "a" + String("00000" + param1).substr(-6);
         var _loc5_:int = param1 / 10000;
         switch(_loc5_)
         {
            case 1:
               _loc3_.push(new ClothesParts("a101450",SkinPosInfo.TOU_FA__QIAN));
               break;
            case 2:
            case 4:
            case 5:
            case 6:
            case 7:
               _loc3_.push(new ClothesParts(_loc4_ + "0",SkinPosInfo.QI_CHONG__QIAN,SkinInfoFactory.SCENE_PET_STAND_MOVIE,ClothesSideTypes.TWO,"4444444455555555"));
               break;
            case 3:
               _loc3_.push(new ClothesParts(_loc4_ + "0",SkinPosInfo.QI_CHONG__QIAN,SkinInfoFactory.SCENE_PET_STAND_MOVIE,ClothesSideTypes.TWO,"000111222333"));
               break;
            case 10:
               _loc3_.push(new ClothesParts(_loc4_ + "0",SkinPosInfo.QI_CHONG__QIAN));
               _loc3_.push(new ClothesParts(_loc4_ + "1",SkinPosInfo.QI_CHONG__HOU));
               break;
            case 11:
               _loc3_.push(new ClothesParts(_loc4_ + "0",SkinPosInfo.CHI_BANG_QIAN));
               _loc3_.push(new ClothesParts(_loc4_ + "1",SkinPosInfo.CHI_BANG_HOU));
               break;
            default:
               _loc6_ = int(this.getClothesDataById(param1).clothAvatarType);
               _loc7_ = ClothesPositionMap.POSITION_MAP[_loc6_];
               if(_loc7_ != null)
               {
                  _loc8_ = 0;
                  while(_loc8_ < _loc7_.length)
                  {
                     _loc3_.push(new ClothesParts(_loc4_ + _loc8_,_loc7_[_loc8_]));
                     _loc8_++;
                  }
               }
         }
         _loc2_.push(_loc3_);
         _loc2_.push(_loc4_);
         return _loc2_;
      }
      
      private function initPart(param1:Clothes, param2:Array) : void
      {
         if(param2[0] == null)
         {
            throw new Error("clothesID为:" + param1.clothesId + " 的ClothesPart部分在文件ClothesPartDatas中未定义");
         }
         param1.parts = param2[0];
         if(param2[1] == null)
         {
            throw new Error("clothesID为:" + param1.clothesId + " 的filename部分在文件ClothesPartDatas中未定义");
         }
         param1.fileName = String(param2[1]);
      }
      
      override public function init() : void
      {
         this.initMyCloths();
         SocketClient.instance.addEventListener(SocketClientEvent.onUserVariablesUpdate,this.onUserVarUpdate);
      }
      
      override public function get materialType() : int
      {
         return MaterialTypes.CLOTHES;
      }
      
      override public function getNewUserMaterial(param1:int, param2:int, param3:int) : UserMaterial
      {
         var _loc4_:Material = this.getMaterialById(param1);
         if(_loc4_ == null)
         {
            throw new Error("invalidate material id:" + param1);
         }
         return new UserClothes(_loc4_,param3);
      }
      
      public function getClothesDataById(param1:int) : Clothes
      {
         return this.getMaterialById(param1) as Clothes;
      }
      
      public function getClothesDataByNo(param1:String) : Clothes
      {
         return this._clothesDataByNo[param1];
      }
      
      public function getClothesDatas() : Object
      {
         return this.materialsMap;
      }
      
      public function getMyClothesInfoById(param1:int) : UserClothes
      {
         return this.myMaterialsMap[param1] as UserClothes;
      }
      
      public function getMyClothesInfos() : Array
      {
         return this.getMyMaterials();
      }
      
      public function getMyAvatarInfo() : AvatarInfo
      {
         return this.myAvatarInfo(this._curModelType).clone();
      }
      
      public function getMyCurCustomizeSuitId() : int
      {
         return this._customizeSuitId;
      }
      
      public function getMyCustomizeSuitInfo() : Vector.<CustomizeSuitInfo>
      {
         return this._customizeSuitInfoList;
      }
      
      public function getAvatarInfoByModelType(param1:int) : AvatarInfo
      {
         return this.myAvatarInfo(param1).clone();
      }
      
      public function getOthersAvatarInfo(param1:String, param2:Function, param3:String = null) : void
      {
         var nickNamemaneger:IUserNameManager;
         var list:Array;
         var info:AvatarInfo = null;
         var avatarStr:String = null;
         var i:String = null;
         var user:User = null;
         var nameKey:String = null;
         var handle:Function = null;
         var userName:String = param1;
         var callback:Function = param2;
         var nickName:String = param3;
         if(userName == null)
         {
         }
         if(nickName == null)
         {
         }
         if(userName == UserInfo.userName || nickName == UserInfo.nickName)
         {
            info = this.getMyAvatarInfo();
            if(info != null && info.getClothes() != null)
            {
               callback.apply(null,[info]);
               return;
            }
         }
         nickNamemaneger = ServiceContainer.getService(IUserNameManager) as IUserNameManager;
         list = SocketClient.instance.activeRoom.getUserList();
         for(i in list)
         {
            user = list[i] as User;
            if(user.getName() == userName || nickNamemaneger.getNickName(user.getName()) == nickName)
            {
               avatarStr = user.getVariable("c");
               info = new AvatarInfo();
               info.setModelType(parseInt(avatarStr.split("@")[0]));
               info.setAvatarInfoWithString(avatarStr);
               callback.apply(null,[info]);
               return;
            }
         }
         nameKey = userName == "" ? nickName : userName;
         avatarStr = this._otherAvatarInfos[nameKey];
         if(avatarStr != null)
         {
            info = new AvatarInfo();
            info.setModelType(parseInt(avatarStr.split("@")[0]));
            info.setAvatarInfoWithString(this.getCurAvatarStr(avatarStr));
            callback.apply(null,[info]);
            return;
         }
         handle = function(param1:SocketClientEvent):void
         {
            if(param1.params.did != nameKey && param1.params.nn != nameKey)
            {
               return;
            }
            SocketClient.instance.removeEventListener(MaterialClient.cmdGetUserWearingClothes,handle);
            var _loc2_:String = param1.params.c;
            if(param1.params.did != null)
            {
               _otherAvatarInfos[nameKey] = _loc2_;
            }
            info = new AvatarInfo();
            if(StringUtil.isNullOrEmpty(_loc2_))
            {
               callback.apply(null,[info]);
            }
            else
            {
               info.setModelType(parseInt(_loc2_.split("@")[0]));
               info.setAvatarInfoWithString(getCurAvatarStr(_loc2_));
               callback.apply(null,[info]);
            }
         };
         SocketClient.instance.addEventListener(MaterialClient.cmdGetUserWearingClothes,handle);
         MaterialClient.instance.getUserWearingClothes(userName,nickName);
      }
      
      public function updateMyWearingClothes(param1:String, param2:int = 0) : void
      {
         var strArr:Array = null;
         var newArr:Array = null;
         var oldArr:Array = null;
         var wearArr:Array = null;
         var takeOffResultStr:String = null;
         var onGetUpdate:Function = null;
         var infoStr:String = null;
         var i:int = 0;
         var clothesStr:String = param1;
         var modelType:int = param2;
         var handleWearStr:Function = function(param1:*):void
         {
            var _loc4_:String = null;
            var _loc5_:String = null;
            var _loc2_:String = "";
            var _loc3_:String = "";
            for each(_loc4_ in newArr)
            {
               if(oldArr.indexOf(_loc4_) == -1)
               {
                  _loc2_ += _loc4_ + ",";
               }
            }
            _loc2_ = formatAvatarStr(_loc2_,",");
            for each(_loc5_ in oldArr)
            {
               if(newArr.indexOf(_loc5_) == -1)
               {
                  _loc3_ += _loc5_ + ",";
               }
            }
            wearArr[param1] = _loc2_;
            takeOffResultStr += _loc3_;
         };
         this._curModelType = modelType;
         strArr = [];
         newArr = [];
         oldArr = [];
         wearArr = ["",""];
         takeOffResultStr = "";
         if(clothesStr.indexOf("&") > -1)
         {
            strArr = clothesStr.split("&");
            i = 0;
            while(i < strArr.length)
            {
               infoStr = strArr[i];
               newArr = infoStr.split(";");
               oldArr = this.myAvatarInfo(i).toString().split(";");
               handleWearStr(i);
               i++;
            }
         }
         else
         {
            strArr[modelType] = clothesStr;
            newArr = clothesStr.split(";");
            oldArr = this.myAvatarInfo(modelType).toString().split(";");
            handleWearStr(modelType);
         }
         takeOffResultStr = this.formatAvatarStr(takeOffResultStr,",");
         onGetUpdate = function(param1:SocketClientEvent):void
         {
            var _loc2_:int = 0;
            SocketClient.instance.removeEventListener(MaterialClient.cmdUpdateWearingClothes,onGetUpdate);
            if(param1.params.r == ResultConst.SUCCESS.resultId)
            {
               setClothUsed(oldArr,false);
               setClothUsed(newArr,true);
               _loc2_ = 0;
               while(_loc2_ < MAX_MODEL_TYPE_NUM)
               {
                  if(Boolean(strArr[_loc2_]))
                  {
                     _myAvatarInfoList[_loc2_].setAvatarInfoWithString(strArr[_loc2_]);
                  }
                  _loc2_++;
               }
               SharedObjectManager.instance.refreshLocalAvatarInfo(myAvatarInfo(modelType).toString());
               dispatchEvent(new ClothesServiceEvent(ClothesServiceEvent.USER_CLOHES_UPDATED,param1.params));
               return;
            }
            throw new Error("更新用户衣服失败，ResultConst value:" + param1.params.r);
         };
         SocketClient.instance.addEventListener(MaterialClient.cmdUpdateWearingClothes,onGetUpdate);
         MaterialClient.instance.updateWearingClothes(wearArr,takeOffResultStr,modelType);
      }
      
      private function formatAvatarStr(param1:String, param2:String = ";") : String
      {
         var _loc3_:Array = [];
         if(param1.indexOf(param2) == -1)
         {
            return param1;
         }
         var _loc4_:Array = param1.split(param2);
         var _loc5_:int = 0;
         while(_loc5_ < _loc4_.length)
         {
            if(Boolean(_loc4_[_loc5_]))
            {
               _loc3_.push(_loc4_[_loc5_]);
            }
            _loc5_++;
         }
         return _loc3_.join(param2);
      }
      
      private function setClothUsed(param1:Array, param2:Boolean) : void
      {
         var _loc4_:int = 0;
         var _loc5_:UserClothes = null;
         var _loc3_:int = 0;
         if(param2)
         {
            _loc3_ = this._curModelType + 1;
         }
         for each(_loc4_ in param1)
         {
            _loc5_ = this.getMyClothesInfoById(_loc4_);
            if(_loc5_ != null)
            {
               _loc5_.setValue("usedUp",_loc3_);
            }
         }
      }
      
      public function getSuitsData() : Object
      {
         return this._suitData;
      }
      
      public function getMySuitsData() : Object
      {
         var _loc1_:ClothesSuit = null;
         this._mySuitData = new Object();
         for each(_loc1_ in this._suitData)
         {
            if(this.hasSuit(_loc1_.suitId))
            {
               this._mySuitData[_loc1_.suitId] = _loc1_;
            }
         }
         return this._mySuitData;
      }
      
      public function getSuitDataById(param1:int) : ClothesSuit
      {
         return this._suitData[param1] as ClothesSuit;
      }
      
      public function getConflictClothes(param1:int, param2:AvatarInfo) : Array
      {
         var _loc6_:ClothesParts = null;
         var _loc7_:Array = null;
         var _loc8_:UserClothes = null;
         var _loc9_:Array = null;
         var _loc10_:ClothesParts = null;
         var _loc3_:Array = [];
         var _loc4_:Clothes = this.getClothesDataById(param1);
         var _loc5_:Array = _loc4_.parts;
         for each(_loc6_ in _loc5_)
         {
            _loc7_ = param2.getClothes();
            for each(_loc8_ in _loc7_)
            {
               _loc9_ = (_loc8_.material as Clothes).parts;
               for each(_loc10_ in _loc9_)
               {
                  if(_loc3_.indexOf(_loc8_.materialId) == -1)
                  {
                     if(_loc6_.clothesPos == _loc10_.clothesPos)
                     {
                        _loc3_.push(_loc8_.materialId);
                     }
                  }
               }
            }
         }
         return _loc3_;
      }
      
      public function isDressSuit(param1:int) : Boolean
      {
         var _loc5_:int = 0;
         var _loc2_:ClothesSuit = this.getSuitDataById(param1);
         if(_loc2_ == null)
         {
            return false;
         }
         var _loc3_:AvatarInfo = this.getMyAvatarInfo();
         var _loc4_:String = ";" + _loc3_.toString() + ";";
         for each(_loc5_ in _loc2_.clothesList)
         {
            if(_loc4_.indexOf(";" + _loc5_ + ";") == -1)
            {
               return false;
            }
         }
         return true;
      }
      
      public function getBatchUsersWearingClothes(param1:String) : void
      {
         SocketClient.instance.addEventListener(MaterialClient.cmdGetBatchUserWearingClothes,this.onGetBatchUserWearingCloth);
         MaterialClient.instance.getBatchUserWearingClothes(param1);
      }
      
      public function updateCurCustomizeSuitId(param1:int) : void
      {
         var handle:Function = null;
         var index:int = param1;
         handle = function(param1:SocketClientEvent):void
         {
            SocketClient.instance.removeEventListener(MaterialClient.cmdUpdateSuitsId,handle);
            if(Boolean(param1.params.hasOwnProperty("r")) && param1.params["r"] != 1)
            {
               NewDialog.showFailMessage("ERROR: " + param1.params["r"]);
               return;
            }
            handleClothesIllegalReset(index,param1.params);
            dispatchEvent(new ClothesServiceEvent(ClothesServiceEvent.UPDATE_CURRENT_CUSTOMIZE_SUIT_ID,param1.params));
         };
         SocketClient.instance.addEventListener(MaterialClient.cmdUpdateSuitsId,handle);
         MaterialClient.instance.updateCurCustomizeSuitId(index);
      }
      
      public function updateCustomizeSuit(param1:int, param2:int, param3:String) : void
      {
         var handle:Function = null;
         var index:int = param1;
         var curModelType:int = param2;
         var clothesIds:String = param3;
         handle = function(param1:SocketClientEvent):void
         {
            SocketClient.instance.removeEventListener(MaterialClient.cmdUpdateSuits,handle);
            if(Boolean(param1.params.hasOwnProperty("r")) && param1.params["r"] != 1)
            {
               NewDialog.showFailMessage("ERROR: " + param1.params["r"]);
               return;
            }
            _customizeSuitId = index;
            _customizeSuitInfoList[index].updateInfo(curModelType,clothesIds);
            handleClothesIllegalReset(index,param1.params);
            dispatchEvent(new ClothesServiceEvent(ClothesServiceEvent.UPDATE_CUSTOMIZE_SUIT,{"isFixed":param1.params["c"]}));
         };
         SocketClient.instance.addEventListener(MaterialClient.cmdUpdateSuits,handle);
         MaterialClient.instance.updateCustomizeSuit(index,curModelType,clothesIds);
      }
      
      public function updateCustomizeSuitName(param1:int, param2:String) : void
      {
         var handle:Function = null;
         var index:int = param1;
         var name:String = param2;
         handle = function(param1:SocketClientEvent):void
         {
            SocketClient.instance.removeEventListener(MaterialClient.cmdUpdateSuitsName,handle);
            Loading.close();
            if(Boolean(param1.params.hasOwnProperty("r")) && param1.params["r"] != 1)
            {
               if(param1.params["r"] == 74)
               {
                  NewDialog.showFailMessage("名字有违规字符，无法使用");
                  return;
               }
               NewDialog.showFailMessage("ERROR: " + param1.params["r"]);
               return;
            }
            _customizeSuitInfoList[index].updateName(name);
            dispatchEvent(new ClothesServiceEvent(ClothesServiceEvent.UPDATE_CUSTOMIZE_SUIT_NAME,param1.params));
         };
         Loading.show();
         SocketClient.instance.addEventListener(MaterialClient.cmdUpdateSuitsName,handle);
         MaterialClient.instance.updateCustomizeSuitName(index,name);
      }
      
      private function handleClothesIllegalReset(param1:int, param2:Object) : void
      {
         var result:Array = null;
         var showClothesLimitTips:Function = null;
         var newClothesIds:Array = null;
         var i:int = 0;
         var clothesIds:Array = null;
         var needDressUnderwear:Boolean = false;
         var clothes:Clothes = null;
         var j:int = 0;
         var index:int = param1;
         var params:Object = param2;
         showClothesLimitTips = function():*
         {
            NewDialog.showFailMessage("以下服装已失效：" + result.join("、"));
         };
         result = [];
         var oldClothesIds:Array = this._customizeSuitInfoList[index].clothesIds;
         if(params.hasOwnProperty("c") && Boolean(params["c"]))
         {
            if(params.hasOwnProperty("s"))
            {
               this._customizeSuitInfoList[index].parseParams(index,params["s"]);
               newClothesIds = this._customizeSuitInfoList[index].clothesIds;
               i = 0;
               while(i < oldClothesIds.length)
               {
                  if(newClothesIds.indexOf(oldClothesIds[i]) <= -1)
                  {
                     result.push(this.getClothesDataById(oldClothesIds[i]).name);
                  }
                  i++;
               }
               clothesIds = this._customizeSuitInfoList[index].clothesIds;
               if(this._customizeSuitInfoList[index].modelType == ClothesModelType.CLASSICAL_MODEL)
               {
                  needDressUnderwear = true;
                  j = 0;
                  while(j < result.length)
                  {
                     clothes = this.getClothesDataById(result[j]);
                     if(Boolean(clothes) && clothes.clothAvatarType == ClothAvatarTypes.FU_ZHUANG)
                     {
                        needDressUnderwear = false;
                     }
                     j++;
                  }
                  if(needDressUnderwear && clothesIds.indexOf(5) == -1)
                  {
                     clothesIds = clothesIds.concat(5);
                  }
               }
               this._customizeSuitInfoList[index].updateInfo(this._customizeSuitInfoList[index].modelType,clothesIds.join(";"));
               this.updateMyWearingClothes(clothesIds.join(";"),this._customizeSuitInfoList[index].modelType);
               if(params.hasOwnProperty("v") && Boolean(params["v"]))
               {
                  NewDialogWithCallback.showFailMessage("你的套装中有VIP专属套装，\n" + "你的VIP已过期，无法继续穿戴哦~",showClothesLimitTips);
               }
               else
               {
                  showClothesLimitTips();
               }
            }
         }
      }
      
      public function hasSuit(param1:int) : Boolean
      {
         var _loc3_:int = 0;
         var _loc2_:ClothesSuit = this.getSuitDataById(param1);
         for each(_loc3_ in _loc2_.clothesList)
         {
            if(!hasMaterial(_loc3_))
            {
               return false;
            }
         }
         return true;
      }
      
      public function getCurModelType() : int
      {
         return this._curModelType;
      }
      
      public function hasAllClothes(param1:Array) : Boolean
      {
         var _loc2_:int = 0;
         while(_loc2_ < param1.length)
         {
            if(!hasMaterial(param1[_loc2_]))
            {
               return false;
            }
            _loc2_++;
         }
         return true;
      }
      
      override public function getView(param1:int, param2:int = 0, param3:int = 0, param4:Boolean = true, param5:ApplicationDomain = null) : MaterialViewContainer
      {
         var clothesId:int = param1;
         var width:int = param2;
         var height:int = param3;
         var autoLoad:Boolean = param4;
         var domain:ApplicationDomain = param5;
         var onGetView:Function = function(param1:MaterialViewContainer):*
         {
            this.onGetView(clothesId,param1);
         };
         var viewCreator:ClothesViewCreator = new ClothesViewCreator();
         return viewCreator.getView(clothesId,onGetView,this,width,height,autoLoad,domain);
      }
      
      override public function getView2D(param1:int, param2:Function, param3:*, param4:ApplicationDomain) : DisplayObject
      {
         var _loc5_:ClothesViewCreator = new ClothesViewCreator();
         return _loc5_.getView2D(param1,param2,param3,param4);
      }
      
      override public function setView(param1:Sprite, param2:int, param3:ApplicationDomain = null, param4:Object = null) : void
      {
         var container:Sprite = param1;
         var materialId:int = param2;
         var domain:ApplicationDomain = param3;
         var extraParams:Object = param4;
         var viewCreator:ClothesViewCreator = new ClothesViewCreator();
         viewCreator.setView(container,materialId,function(param1:MaterialViewContainer):void
         {
            var _loc2_:Number = Math.max(param1.width,param1.height);
            param1.scaleX = param1.scaleY = ICON_STANDARD_SIZE / _loc2_;
            param1.x = (ICON_STANDARD_SIZE - param1.width) / 2;
            param1.y = (ICON_STANDARD_SIZE - param1.height) / 2;
         },this,domain);
      }
      
      private function initMyCloths() : void
      {
         var userClothes:UserClothes = null;
         var handle:Function = null;
         var getMaterialDataService:IGetMaterialDataService = ServiceContainer.getService(IGetMaterialDataService) as IGetMaterialDataService;
         var clothesInfo:Array = getMaterialDataService.getMaterialData(MaterialTypes.CLOTHES) as Array;
         var myMaterials:Array = AvatarInfoUtils.parseClothesInfo(clothesInfo);
         for each(userClothes in myMaterials)
         {
            this.addMyMaterial(userClothes);
         }
         handle = function(param1:SocketClientEvent):void
         {
            var _loc3_:String = null;
            var _loc7_:Array = null;
            var _loc8_:AvatarInfo = null;
            var _loc9_:CustomizeSuitInfo = null;
            SocketClient.instance.removeEventListener(MaterialClient.cmdGetUserWearingClothes,handle);
            var _loc2_:String = param1.params.c;
            if(_loc2_.indexOf("@") > -1)
            {
               _loc7_ = _loc2_.split("@");
               _curModelType = _loc7_[0];
               _loc3_ = _loc7_[1];
            }
            else
            {
               _curModelType = ClothesModelType.CLASSICAL_MODEL;
               _loc3_ = _loc2_ + "&";
            }
            _myAvatarInfoList = new Vector.<AvatarInfo>();
            var _loc4_:int = 0;
            while(_loc4_ < MAX_MODEL_TYPE_NUM)
            {
               _loc8_ = new AvatarInfo();
               _loc8_.setModelType(_loc4_);
               _loc8_.setAvatarInfoWithString(_loc3_.split("&")[_loc4_]);
               _myAvatarInfoList.push(_loc8_);
               _loc4_++;
            }
            _customizeSuitId = param1.params.csi - 1;
            var _loc5_:Array = param1.params.s;
            _customizeSuitInfoList = new Vector.<CustomizeSuitInfo>();
            var _loc6_:int = 0;
            while(Boolean(_loc5_) && _loc6_ < MAX_CUSTOMIZE_SUIT_NUM)
            {
               if(_loc6_ < _loc5_.length)
               {
                  _loc9_ = new CustomizeSuitInfo();
                  _loc9_.parseParams(_loc6_,_loc5_[_loc6_]);
                  _customizeSuitInfoList.push(_loc9_);
               }
               _loc6_++;
            }
            onInited();
         };
         SocketClient.instance.addEventListener(MaterialClient.cmdGetUserWearingClothes,handle);
         MaterialClient.instance.getUserWearingClothes();
      }
      
      private function myAvatarInfo(param1:int) : AvatarInfo
      {
         return this._myAvatarInfoList[param1].clone();
      }
      
      private function getCurAvatarStr(param1:String) : String
      {
         var _loc2_:Array = null;
         var _loc3_:int = 0;
         var _loc4_:String = null;
         if(param1 != "")
         {
            _loc2_ = param1.split("@");
            _loc3_ = int(_loc2_[0]);
            _loc4_ = _loc2_[1];
            return _loc4_.split("&")[_loc3_];
         }
         return "";
      }
      
      private function onUserVarUpdate(param1:SocketClientEvent) : void
      {
         var _loc6_:String = null;
         var _loc2_:Array = param1.params.changedVars;
         if(!_loc2_.hasOwnProperty(USER_VAR_KEY))
         {
            return;
         }
         var _loc3_:User = param1.params.user;
         if(_loc3_.getName() != UserInfo.userName)
         {
            return;
         }
         var _loc4_:String = _loc3_.getVariable(USER_VAR_KEY);
         if(_loc4_.indexOf("@") > -1)
         {
            this._curModelType = parseInt(_loc4_.split("@")[0]);
            _loc4_ = _loc4_.split("@")[1];
         }
         var _loc5_:Array = _loc4_.split("&");
         var _loc7_:int = 0;
         while(_loc7_ < _loc5_.length)
         {
            _loc6_ = this.handleFormatClothesStr(_loc5_[_loc7_]);
            this._myAvatarInfoList[_loc7_].setAvatarInfoWithString(_loc6_);
            _loc7_++;
         }
         dispatchEvent(new ClothesServiceEvent(ClothesServiceEvent.USER_CLOHES_UPDATED,param1.params));
      }
      
      private function handleFormatClothesStr(param1:String) : String
      {
         var _loc2_:Array = param1.split(";");
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_.length)
         {
            if(int(_loc2_[_loc3_]) > 100000 && int(_loc2_[_loc3_]) < 110000)
            {
               _loc2_.splice(_loc3_);
               _loc3_--;
            }
            _loc3_++;
         }
         return _loc2_.join(";");
      }
      
      private function onGetBatchUserWearingCloth(param1:SocketClientEvent) : void
      {
         SocketClient.instance.removeEventListener(MaterialClient.cmdGetBatchUserWearingClothes,this.onGetBatchUserWearingCloth);
         this.dispatchEvent(new ClothesServiceEvent(ClothesServiceEvent.GET_BATCH_MY_WEARING_CLOTHES,param1.params));
      }
   }
}

