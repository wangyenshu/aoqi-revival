// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.clothes
{
   import mmo.config.ConfigReader;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.avatar.SkinPosInfo;
   
   public class AvatarInfoUtils
   {
      
      public function AvatarInfoUtils()
      {
         super();
      }
      
      public static function parseClothesInfo(param1:Array) : Array
      {
         var _loc4_:Object = null;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:Clothes = null;
         var _loc8_:UserClothes = null;
         var _loc2_:Array = [];
         if(param1.length < 1)
         {
            return _loc2_;
         }
         var _loc3_:IClothesService = ServiceContainer.getService(IClothesService) as IClothesService;
         for each(_loc4_ in param1)
         {
            _loc5_ = int(_loc4_.i);
            _loc6_ = int(_loc4_.w);
            _loc7_ = _loc3_.getClothesDataById(_loc5_);
            if(_loc7_ == null)
            {
               if(ConfigReader.instance.debug)
               {
                  throw new Error("can\'t find clothes:" + _loc5_);
               }
            }
            else
            {
               _loc8_ = new UserClothes(_loc7_,_loc6_);
               _loc8_.gatherTime = _loc4_.gt;
               _loc2_.push(_loc8_);
            }
         }
         return _loc2_;
      }
      
      public static function parseAvatarInfo(param1:String) : Array
      {
         var _loc7_:String = null;
         var _loc8_:int = 0;
         var _loc9_:Clothes = null;
         var _loc2_:Array = [];
         var _loc3_:Array = [];
         var _loc4_:Array = [];
         var _loc5_:int = 0;
         if(param1 == null || param1.length < 1)
         {
            return _loc2_;
         }
         var _loc6_:IClothesService = ServiceContainer.getService(IClothesService) as IClothesService;
         if(param1.indexOf("@") > -1)
         {
            _loc5_ = parseInt(param1.split("@")[0]);
            _loc4_ = String(param1.split("@")[1]).split("&");
            _loc3_ = String(_loc4_[_loc5_]).split(";");
         }
         else if(param1.indexOf("&") > -1)
         {
            _loc4_ = param1.split("&");
            _loc3_ = String(_loc4_[_loc5_]).split(";");
         }
         else
         {
            _loc3_ = param1.split(";");
         }
         for each(_loc7_ in _loc3_)
         {
            if(_loc7_.length < 1)
            {
               if(ConfigReader.instance.debug)
               {
                  throw new Error("错误的单件服装信息!" + param1);
               }
            }
            else
            {
               _loc8_ = int(_loc7_);
               _loc9_ = _loc6_.getClothesDataById(_loc8_);
               if(_loc9_ == null)
               {
                  if(ConfigReader.instance.debug)
                  {
                     throw new Error("can\'t find clothes:" + _loc8_);
                  }
               }
               else
               {
                  _loc2_.push(new UserClothes(_loc9_,_loc5_ + 1,1));
               }
            }
         }
         return _loc2_;
      }
      
      public static function selectClothesForGivenPart(param1:AvatarInfo, param2:Array) : AvatarInfo
      {
         var _loc4_:int = 0;
         var _loc5_:Array = null;
         var _loc6_:UserClothes = null;
         var _loc7_:AvatarInfo = null;
         var _loc8_:Array = null;
         var _loc9_:ClothesParts = null;
         var _loc3_:Array = [];
         for each(_loc4_ in param2)
         {
            _loc3_[_loc4_] = _loc4_;
         }
         _loc5_ = [];
         for each(_loc6_ in param1.getClothes())
         {
            _loc8_ = (_loc6_.material as Clothes).parts;
            for each(_loc9_ in _loc8_)
            {
               if(_loc3_[_loc9_.clothesPos] == _loc9_.clothesPos)
               {
                  _loc5_.push(_loc6_);
                  break;
               }
            }
         }
         _loc7_ = new AvatarInfo();
         _loc7_.setClothes(_loc5_);
         _loc7_.setModelType(param1.getModelType());
         return _loc7_;
      }
      
      public static function selectClothesOnHead(param1:AvatarInfo) : AvatarInfo
      {
         var _loc2_:Array = [SkinPosInfo.TOU_FA__QIAN,SkinPosInfo.TOU_FA__HOU,SkinPosInfo.MIAN_BU_ZHUANG_SHI,SkinPosInfo.DI_SE__TOU_BU];
         return selectClothesForGivenPart(param1,_loc2_);
      }
   }
}

