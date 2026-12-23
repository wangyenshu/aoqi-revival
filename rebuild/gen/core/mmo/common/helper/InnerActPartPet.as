// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.helper
{
   import com.adobe.utils.StringUtil;
   import com.fairygui.GComponent;
   import mmo.common.DisplayUtil;
   import mmo.common.utils.tips.TipsManager;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.changepetskin.IChangePetSkinService;
   import mmo.interfaces.pet.data.IPetDataService;
   import mmo.interfaces.pet.data.IPetDictionaryDataService;
   import mmo.interfaces.pet.data.PetBriefInfo;
   import mmo.interfaces.pet.data.PetDictionaryDataItem;
   import mmo.interfaces.pet.peticon.PetIconContainer;
   import mmo.interfaces.pet.peticon.PetIconType;
   import mmo.interfaces.rentpet.IRentPetService;
   import mmo.interfaces.rentpet.RentPetInfo;
   import mmo.interfaces.task.ITaskHelper;
   
   internal class InnerActPartPet
   {
      
      public function InnerActPartPet()
      {
         super();
      }
      
      private static function lockScreen(param1:Boolean, param2:Number = 0, param3:Boolean = false) : void
      {
         var _loc4_:ITaskHelper = ServiceContainer.getService(ITaskHelper);
         _loc4_.lockScreen(param1,param2,param3);
      }
      
      private static function applyCallback(param1:Function, param2:* = null, param3:* = null) : void
      {
         if(param1 != null)
         {
            param1.apply(param3,param2);
         }
      }
      
      private static function get petDictionaryDataService() : IPetDictionaryDataService
      {
         return ServiceContainer.getService(IPetDictionaryDataService);
      }
      
      public static function parseSealPetStrToArray(param1:String) : Array
      {
         var _loc5_:String = null;
         var _loc6_:Array = null;
         if(StringUtil.isNullOrEmpty(param1))
         {
            return [];
         }
         var _loc2_:Array = param1.split("#");
         var _loc3_:Array = [];
         var _loc4_:int = 0;
         while(_loc4_ < _loc2_.length)
         {
            _loc5_ = _loc2_[_loc4_];
            _loc6_ = _loc5_.split(":");
            if(_loc6_.length >= 2)
            {
               _loc3_.push(int(_loc6_[0]));
            }
            _loc4_++;
         }
         return _loc3_;
      }
      
      public static function parseSealPetStrToInfoArray(param1:String) : Array
      {
         var _loc5_:ActSealPetInfo = null;
         if(StringUtil.isNullOrEmpty(param1))
         {
            return [];
         }
         var _loc2_:Array = param1.split("#");
         var _loc3_:Array = [];
         var _loc4_:int = 0;
         while(_loc4_ < _loc2_.length)
         {
            _loc5_ = ActSealPetInfo.parseInfo(_loc2_[_loc4_]);
            _loc3_.push(_loc5_);
            _loc4_++;
         }
         return _loc3_;
      }
      
      public static function addPetOrSkinTips(param1:*, param2:int) : void
      {
         var _loc5_:IChangePetSkinService = null;
         var _loc6_:Array = null;
         var _loc7_:Array = null;
         var _loc8_:int = 0;
         if(param1 == null)
         {
            return;
         }
         var _loc3_:PetDictionaryDataItem = petDictionaryDataService.getDataItemByRaceId(param2);
         if(_loc3_ == null)
         {
            return;
         }
         var _loc4_:String = _loc3_.orgName;
         if(_loc3_.isSkin())
         {
            _loc5_ = ServiceContainer.getService(IChangePetSkinService);
            _loc6_ = _loc5_.getSuitableRaceIdBySkinId(param2);
            _loc7_ = [];
            for each(_loc8_ in _loc6_)
            {
               _loc7_.push(petDictionaryDataService.getDataItemByRaceId(_loc8_).orgName);
            }
            TipsManager.getInstance().addComplexTips(param1,_loc4_,"皮肤特效(适用于" + _loc7_.join(",") + ")");
         }
         else
         {
            TipsManager.getInstance().addComplexTips(param1,_loc4_,"精灵解析");
         }
      }
      
      public static function getPetInfoByPetId(param1:int) : PetBriefInfo
      {
         var _loc4_:PetBriefInfo = null;
         var _loc2_:IPetDataService = ServiceContainer.getService(IPetDataService);
         var _loc3_:Array = _loc2_.getMyPets();
         var _loc5_:int = 0;
         while(_loc5_ < _loc3_.length)
         {
            _loc4_ = _loc3_[_loc5_];
            if(_loc4_.id == param1)
            {
               return _loc4_;
            }
            _loc4_ = _loc4_.summonedPetBriefInfo;
            if(_loc4_ != null && _loc4_.id == param1)
            {
               return _loc4_;
            }
            _loc5_++;
         }
         var _loc6_:IRentPetService = ServiceContainer.getService(IRentPetService);
         var _loc7_:RentPetInfo = _loc6_.getRentPetInfo();
         if(_loc7_ != null)
         {
            _loc4_ = _loc7_.getBriefInfo();
            if(_loc4_ != null && _loc4_.id == param1)
            {
               return _loc4_;
            }
         }
         return null;
      }
      
      public static function setPetIconRectSwiftly(param1:GComponent, param2:int) : void
      {
         var _loc3_:Number = 114;
         var _loc4_:Number = 164;
         var _loc5_:Number = 0.5;
         var _loc6_:Number = Math.max(param1.width / _loc3_,param1.height / _loc4_);
         var _loc7_:GComponent = new GComponent(new PetIconContainer(param2,PetIconType.RECTANGLE,0,0,true,false,1,null,true,null,false));
         var _loc8_:Number = Math.max(0,(_loc4_ * _loc6_ - param1.height) / 2);
         _loc7_.x = param1.width / 2;
         _loc7_.y = param1.height / 2 - _loc8_ * Math.max(0,Math.min(1,_loc5_));
         _loc7_.setScale(_loc6_,_loc6_);
         DisplayUtil.clearContainer(param1,false);
         param1.addChild(_loc7_);
      }
   }
}

