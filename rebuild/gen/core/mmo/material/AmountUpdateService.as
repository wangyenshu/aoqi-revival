// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material
{
   import com.adobe.utils.StringUtil;
   import flash.events.EventDispatcher;
   import mmo.common.DateUtil;
   import mmo.common.GlobalVariable;
   import mmo.config.ConfigReader;
   import mmo.framework.comm.SocketClient;
   import mmo.framework.comm.SocketClientEvent;
   import mmo.interfaces.InitServiceEvent;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.material.AddMaterialFailData;
   import mmo.interfaces.material.AmountUpdateEvent;
   import mmo.interfaces.material.IAmountUpdateService;
   import mmo.interfaces.material.IMaterialFactory;
   import mmo.interfaces.material.IMaterialService;
   import mmo.interfaces.material.MaterialCommonData;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.interfaces.material.UserMaterial;
   import mmo.interfaces.material.discountcard.IDiscountCardService;
   import mmo.interfaces.material.friendshipcollection.IFriendshipCollectionService;
   import mmo.interfaces.material.petexppool.UserPetExpItem;
   import mmo.interfaces.material.ridecard.RideCard;
   import mmo.interfaces.material.ridecard.RideCardTypes;
   import mmo.material.client.MaterialClient;
   
   public class AmountUpdateService extends EventDispatcher implements IAmountUpdateService
   {
      
      public static const Type_Diamond:int = 1;
      
      public static const Type_Material:int = 2;
      
      private var _materialFactory:IMaterialFactory;
      
      private var key:int = 0;
      
      private var obj:Object = {};
      
      private var cannotAddMaterialObj:Object = {};
      
      private var cannotAddMaterialObjToMail:Object = {};
      
      private var _debug:Boolean;
      
      public function AmountUpdateService()
      {
         super();
      }
      
      private function getMaterialService(param1:int) : IMaterialService
      {
         if(this._materialFactory == null)
         {
            this._materialFactory = ServiceContainer.getService(IMaterialFactory) as IMaterialFactory;
         }
         return this._materialFactory.getService(param1);
      }
      
      public function init() : void
      {
         SocketClient.instance.addEventListener(MaterialClient.onMaterialAmountUpdated,this.onAmountUpdated);
         SocketClient.instance.addEventListener(MaterialClient.onMaterialReachMax,this.onReachMax);
         SocketClient.instance.addEventListener(MaterialClient.onMaterialReachMaxToMail,this.onReachMaxToMail);
         this.dispatchEvent(new InitServiceEvent(InitServiceEvent.onInited,{}));
         this._debug = ConfigReader.instance.debug;
      }
      
      private function onReachMax(param1:SocketClientEvent) : void
      {
         var _loc7_:Object = null;
         var _loc8_:AddMaterialFailData = null;
         var _loc2_:Object = param1.params;
         if(_loc2_.c == null || _loc2_.c == 0)
         {
            return;
         }
         var _loc3_:int = int(_loc2_.c);
         var _loc4_:int = int(_loc2_.t);
         var _loc5_:Array = _loc2_.l;
         if(this.cannotAddMaterialObj[_loc3_] == null)
         {
            this.cannotAddMaterialObj[_loc3_] = [];
         }
         var _loc6_:Array = this.cannotAddMaterialObj[_loc3_];
         for each(_loc7_ in _loc5_)
         {
            _loc8_ = new AddMaterialFailData(_loc4_,_loc7_.i,_loc7_.r);
            _loc6_.push(_loc8_);
         }
      }
      
      private function onReachMaxToMail(param1:SocketClientEvent) : void
      {
         var _loc8_:int = 0;
         var _loc9_:String = null;
         var _loc2_:Object = param1.params;
         if(_loc2_.c == null || _loc2_.c == 0)
         {
            return;
         }
         var _loc3_:int = int(_loc2_["c"]);
         var _loc4_:int = int(_loc2_["type"]);
         var _loc5_:String = _loc2_["data"];
         if(StringUtil.isNullOrEmpty(_loc5_))
         {
            return;
         }
         var _loc6_:String = "";
         if(_loc4_ == Type_Diamond)
         {
            _loc6_ = "【" + _loc5_ + "】已发送至邮箱，请注意及时查收。";
         }
         else if(_loc4_ == Type_Material)
         {
            _loc8_ = _loc5_.indexOf("#");
            if(_loc8_ > 0)
            {
               _loc9_ = _loc5_.substr(0,_loc8_);
               _loc5_ = _loc5_.substr(_loc8_ + 1);
               if(_loc9_ == "null" || Boolean(StringUtil.isNullOrEmpty(_loc9_)))
               {
                  _loc6_ = "【" + _loc5_ + "】已达到物品获得上限，剩余部分已发送至邮箱，请注意及时查收。";
               }
               else
               {
                  _loc6_ = "【" + _loc5_ + "】已达到物品获得上限，剩余部分已发送至邮箱，邮件将于" + _loc9_ + "过期，请注意及时查收。";
               }
            }
            else
            {
               if(_loc8_ == 0)
               {
                  _loc5_ = _loc5_.substr(_loc8_ + 1);
               }
               _loc6_ = "【" + _loc5_ + "】已达到物品获得上限，剩余部分已发送至邮箱，请注意及时查收。";
            }
         }
         if(_loc6_ == "")
         {
            return;
         }
         if(this.cannotAddMaterialObjToMail[_loc3_] == null)
         {
            this.cannotAddMaterialObjToMail[_loc3_] = [];
         }
         var _loc7_:Array = this.cannotAddMaterialObjToMail[_loc3_];
         _loc7_.push(_loc6_);
      }
      
      public function getServerMaterialKey() : int
      {
         if(this._debug && GlobalVariable.instance.getVar("__PLAY_BOOT_STATE_CONCURRENT_SERVICE_INITED__") != "OK")
         {
            throw new Error("[DEBUG_ONLY] Call ci generation before service inited.");
         }
         ++this.key;
         return this.key;
      }
      
      public function getServerMaterialValue(param1:int) : Array
      {
         var _loc2_:Array = this.obj[param1];
         delete this.obj[param1];
         return _loc2_;
      }
      
      public function hasServerMaterialValue(param1:int) : Boolean
      {
         return this.obj.hasOwnProperty(param1.toString());
      }
      
      public function getAddMaterialFailDatas(param1:int) : Array
      {
         var _loc2_:Array = this.cannotAddMaterialObj[param1];
         delete this.cannotAddMaterialObj[param1];
         return _loc2_;
      }
      
      public function getAddMaterialFailToMailDatas(param1:int) : Array
      {
         if(param1 <= 0 || !this.cannotAddMaterialObjToMail.hasOwnProperty(param1 + ""))
         {
            return null;
         }
         var _loc2_:Array = this.cannotAddMaterialObjToMail[param1];
         delete this.cannotAddMaterialObjToMail[param1];
         return _loc2_;
      }
      
      private function onAmountUpdated(param1:SocketClientEvent) : void
      {
         var _loc5_:UserMaterial = null;
         var _loc7_:Object = null;
         var _loc8_:int = 0;
         var _loc9_:int = 0;
         var _loc10_:int = 0;
         var _loc11_:Array = null;
         if(this._debug && GlobalVariable.instance.getVar("__PLAY_BOOT_STATE_CONCURRENT_SERVICE_INITED__") != "OK")
         {
            throw new Error("[DEBUG_ONLY] Data of 3_0 received before service inited.");
         }
         var _loc2_:int = int(param1.params.t);
         var _loc3_:int = int(param1.params.c);
         var _loc4_:Array = param1.params.l;
         if(_loc3_ != 0 && this.obj[_loc3_] == null)
         {
            this.obj[_loc3_] = [];
         }
         var _loc6_:IMaterialService = this.getMaterialService(_loc2_);
         for each(_loc7_ in _loc4_)
         {
            _loc8_ = int(_loc7_.i);
            _loc9_ = 0;
            _loc10_ = int(_loc7_.n);
            if(_loc3_ != 0)
            {
               if(_loc2_ == MaterialTypes.RIDE_CARD)
               {
                  _loc11_ = [_loc2_,_loc8_,1];
               }
               else if(_loc2_ == MaterialTypes.DISCOUNT_CARD)
               {
                  _loc11_ = [_loc2_,_loc7_.rcid,_loc10_];
               }
               else if(_loc2_ == MaterialTypes.FRIENDSHIP_COLLECTION)
               {
                  _loc11_ = [_loc2_,_loc7_.di,1];
               }
               else if(MaterialCommonData.isNeed4Elements(_loc2_))
               {
                  _loc11_ = [_loc2_,_loc8_,_loc10_,1];
               }
               else
               {
                  _loc11_ = [_loc2_,_loc8_,_loc10_];
               }
               (this.obj[_loc3_] as Array).push(MaterialCommonData.create(_loc11_.join(":")));
            }
            if(_loc6_ != null)
            {
               if(MaterialTypes.FRIENDSHIP_COLLECTION == _loc2_)
               {
                  _loc5_ = this.addUserMaterial(_loc6_,_loc7_);
               }
               else
               {
                  if(MaterialTypes.HOMELAND_ITEM == _loc2_ || MaterialTypes.EQUIPMENT4PET_ITEM == _loc2_ || MaterialTypes.E4P_AWAKEN_ITEM == _loc2_)
                  {
                     continue;
                  }
                  if(MaterialTypes.RIDE_SEAL_CARD == _loc2_)
                  {
                     _loc5_ = this.addUserMaterial(_loc6_,_loc7_);
                     _loc5_.setExtraInfo("sealCardNum",_loc10_);
                  }
                  else
                  {
                     _loc5_ = _loc6_.getMyMaterialById(_loc8_);
                     if(_loc5_ != null)
                     {
                        this.updateAmount(_loc6_,_loc5_,_loc7_);
                     }
                     else
                     {
                        _loc5_ = this.addUserMaterial(_loc6_,_loc7_);
                     }
                  }
               }
               this.dispatchEvent(new AmountUpdateEvent(AmountUpdateEvent.ON_USERMATERIAL_CHANGED,{"userMaterial":_loc5_}));
            }
         }
         this.dispatchEvent(new AmountUpdateEvent(AmountUpdateEvent.AMOUNT_UPDATE));
      }
      
      private function updateAmount(param1:IMaterialService, param2:UserMaterial, param3:Object) : void
      {
         var _loc8_:Number = NaN;
         var _loc4_:int = int(param3.i);
         var _loc5_:int = 0;
         var _loc6_:UserPetExpItem = param2 as UserPetExpItem;
         var _loc7_:Number = _loc6_ != null ? Number(param3.n) : int(param3.n);
         if(_loc7_ != 0)
         {
            _loc8_ = (_loc6_ != null ? _loc6_.quantityNumber : param2.quantity) + _loc7_;
            if(_loc6_ != null)
            {
               _loc6_.setQuantityNumber(_loc8_);
            }
            else
            {
               param2.setQuantity(_loc8_);
            }
            if(_loc8_ == 0)
            {
               param1.removeObject(param2);
            }
         }
         if(_loc5_ != 0)
         {
            param2.setValue(UserMaterial.propertyUseUp,param2.usedUp + _loc5_);
         }
      }
      
      private function addUserMaterial(param1:IMaterialService, param2:Object) : UserMaterial
      {
         var _loc6_:UserMaterial = null;
         var _loc3_:int = int(param2.i);
         var _loc4_:int = 0;
         var _loc5_:int = int(param2.n);
         if(param1.materialType == MaterialTypes.RIDE_CARD && RideCard(param1.getMaterialById(_loc3_)).type == RideCardTypes.Temporarily)
         {
            _loc5_ += DateUtil.getServerTimeInMS() / 1000;
         }
         if(param1.materialType == MaterialTypes.DISCOUNT_CARD)
         {
            _loc6_ = IDiscountCardService(param1).getNewDiscountCard(param2.i,param2.rcid,param2.n,param2.od);
         }
         else if(param1.materialType == MaterialTypes.FRIENDSHIP_COLLECTION)
         {
            _loc6_ = IFriendshipCollectionService(param1).getNewCollection(param2.di,param2.sn,param2.gd);
         }
         else
         {
            _loc6_ = param1.getNewUserMaterial(_loc3_,_loc5_,_loc4_);
         }
         param1.addObject(_loc6_);
         return _loc6_;
      }
   }
}

