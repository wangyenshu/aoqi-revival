// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material
{
   import flash.utils.getDefinitionByName;
   import mmo.config.ConfigReader;
   import mmo.interfaces.ServiceContainer;
   
   public class MaterialCommonData
   {
      
      private var _type:int;
      
      private var _id:int;
      
      private var _num:int;
      
      private var _reserve1:int = -1;
      
      private var _reserve2:int = -1;
      
      private var _backwardCompatible:Boolean = false;
      
      public function MaterialCommonData(param1:*, param2:int = -1, param3:int = -1)
      {
         var _loc4_:Array = null;
         super();
         if(param1 is int)
         {
            if(isNeed4Elements(param1))
            {
               this._backwardCompatible = true;
            }
            this._type = param1;
            this._id = param2;
            this._num = param3;
         }
         if(param1 is String)
         {
            _loc4_ = String(param1).split(":");
            if(_loc4_.length == 4)
            {
               this._type = parseInt(_loc4_[0]);
               this._id = parseInt(_loc4_[1]);
               this._num = parseInt(_loc4_[3]);
               this._reserve1 = parseInt(_loc4_[2]);
            }
            else
            {
               if(_loc4_.length != 3)
               {
                  if(ConfigReader.instance.debug)
                  {
                     throw new Error("Invalid material str: " + param1);
                  }
               }
               this._type = parseInt(_loc4_[0]);
               if(isNeed4Elements(this._type))
               {
                  this._backwardCompatible = true;
               }
               this._id = parseInt(_loc4_[1]);
               this._num = parseInt(_loc4_[2]);
            }
         }
      }
      
      public static function create(param1:String) : MaterialCommonData
      {
         var _loc2_:Array = param1.split(":");
         var _loc3_:int = parseInt(_loc2_[0]);
         if(_loc2_.length == 3)
         {
            if(isNeed4Elements(_loc3_))
            {
               param1 += ":1";
            }
         }
         else if(_loc2_.length != 4 && Boolean(ConfigReader.instance.debug))
         {
            throw new Error("Invalid material str: " + param1);
         }
         return new MaterialCommonData(param1);
      }
      
      public static function isNeed4Elements(param1:int) : Boolean
      {
         return param1 == MaterialTypes.TYPE_PET || param1 == MaterialTypes.TYPE_STARGOD || param1 == MaterialTypes.HOMELAND_ITEM || param1 == MaterialTypes.EQUIPMENT4PET_ITEM || param1 == MaterialTypes.E4P_AWAKEN_ITEM || param1 == MaterialTypes.LEGEND_STONE || param1 == MaterialTypes.RIDE_PET_CARD;
      }
      
      public static function parseStrToArray(param1:String, param2:Boolean = false) : Array
      {
         var _loc6_:MaterialCommonData = null;
         var _loc8_:String = null;
         var _loc9_:int = 0;
         if(param1 == "" || param1 == null)
         {
            return null;
         }
         var _loc3_:Object = param2 ? {} : null;
         var _loc4_:Array = param1.split("#");
         var _loc5_:Array = [];
         var _loc7_:* = 0;
         while(_loc7_ < _loc4_.length)
         {
            _loc6_ = param2 ? create(_loc4_[_loc7_]) : new MaterialCommonData(_loc4_[_loc7_]);
            if(param2)
            {
               _loc8_ = _loc6_.key;
               _loc9_ = _loc6_._num;
               if(_loc3_.hasOwnProperty(_loc8_))
               {
                  _loc6_ = _loc3_[_loc8_];
                  _loc6_._num += _loc9_;
               }
               else
               {
                  _loc3_[_loc8_] = _loc6_;
                  _loc5_.push(_loc6_);
               }
            }
            else
            {
               _loc5_.push(_loc6_);
            }
            _loc7_++;
         }
         return _loc5_;
      }
      
      public static function parseStrToArray2(param1:String) : Array
      {
         if(param1 == "" || param1 == null)
         {
            return null;
         }
         var _loc2_:Array = param1.split("#");
         var _loc3_:Array = [];
         var _loc4_:* = 0;
         while(_loc4_ < _loc2_.length)
         {
            _loc3_.push(create(_loc2_[_loc4_]));
            _loc4_++;
         }
         return _loc3_;
      }
      
      public static function formatAll(param1:*, param2:String = null, param3:String = null) : String
      {
         var datas:Array;
         var strOrDatas:* = param1;
         var separator:String = param2;
         var numIndicator:String = param3;
         if(separator == null)
         {
            separator = "，";
         }
         datas = strOrDatas is String ? parseStrToArray(strOrDatas,true) : strOrDatas;
         return datas.map(function(param1:MaterialCommonData, param2:int, param3:Array):String
         {
            return param1.format(numIndicator);
         }).join(separator);
      }
      
      public function is4Elements() : Boolean
      {
         return isNeed4Elements(this._type);
      }
      
      public function getMaterial() : Material
      {
         var _loc1_:IMaterialService = null;
         if(MaterialTypes.LEGEND_STONE == this.type)
         {
            _loc1_ = ServiceContainer.getMaterialService(MaterialTypes.LEGEND_ITEM);
            return _loc1_.getMaterialById(this.id);
         }
         _loc1_ = ServiceContainer.getMaterialService(this.type);
         return _loc1_.getMaterialById(this.id);
      }
      
      private function get key() : String
      {
         if(this._reserve1 != -1)
         {
            return this._type + ":" + this._id + ":" + this._reserve1;
         }
         return this._type + ":" + this._id;
      }
      
      public function get type() : int
      {
         return this._type;
      }
      
      public function get id() : int
      {
         return this._id;
      }
      
      public function get num() : int
      {
         return this._num;
      }
      
      public function get reserve1() : int
      {
         if(this._reserve1 == -1)
         {
            if(this._backwardCompatible)
            {
               if(isNeed4Elements(this._type))
               {
                  return this._num;
               }
            }
         }
         return this._reserve1;
      }
      
      protected function setReserve1(param1:int) : void
      {
         this._reserve1 = param1;
      }
      
      public function get name() : String
      {
         if(this._reserve1 != -1)
         {
            switch(this._type)
            {
               case MaterialTypes.LEGEND_ITEM:
               case MaterialTypes.LEGEND_STONE:
                  return this._reserve1 + "级" + this.getMaterial().name;
               case MaterialTypes.EQUIPMENT4PET_ITEM:
                  return this._reserve1 + "星" + this.getMaterial().name;
            }
         }
         return this.getMaterial().name;
      }
      
      public function format(param1:String = null) : String
      {
         if(param1 == null)
         {
            param1 = "*";
         }
         return this.name + param1 + this._num;
      }
      
      public function toString() : String
      {
         if(this._reserve1 != -1)
         {
            return this._type + ":" + this._id + ":" + this._reserve1 + ":" + this._num;
         }
         return this._type + ":" + this._id + ":" + this._num;
      }
   }
}

