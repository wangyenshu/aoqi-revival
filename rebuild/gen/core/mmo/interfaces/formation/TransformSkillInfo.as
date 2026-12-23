// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.formation
{
   import com.adobe.utils.StringUtil;
   import mmo.interfaces.ServiceContainer;
   
   internal class TransformSkillInfo implements ITransformSkillInfo
   {
      
      private var _transformer:int;
      
      private var _transformSkill:int = -1;
      
      private var _effectMap:Object = {};
      
      private var _len:int = 0;
      
      private var _transformSkillDefine:ITransformSkillDefine;
      
      public function TransformSkillInfo(param1:int = -1, param2:int = -1)
      {
         super();
         this._transformer = param1;
         this.setTransformSkill(param2);
      }
      
      public static function parse(param1:Object, param2:FormationBase) : TransformSkillInfo
      {
         var str:String;
         var arr:Array;
         var petEffectArr:Array;
         var info:TransformSkillInfo = null;
         var pet:Object = null;
         var psArray:Array = null;
         var i:int = 0;
         var id:int = 0;
         var obj:Object = param1;
         var formation:FormationBase = param2;
         if(obj != null)
         {
            if(obj is TransformSkillInfo)
            {
               return TransformSkillInfo(obj).clone();
            }
            if(!(obj is String))
            {
               throw new Error("Not support type: " + typeof obj);
            }
         }
         str = obj as String;
         info = new TransformSkillInfo();
         if(StringUtil.isNullOrEmpty(str))
         {
            return info;
         }
         arr = str.split("&");
         info.setTransformSkill(int(arr[0]));
         if(info._transformSkill > 0)
         {
            psArray = formation.getPetSeries();
            i = 0;
            while(i < psArray.length)
            {
               id = int(psArray[i]);
               if(id > 0 && (pet = formation.getPetById(id)) != null && getTransformSkillFromObj(pet) == info._transformSkill)
               {
                  info._transformer = id;
                  break;
               }
               i++;
            }
         }
         info._effectMap = {};
         if(arr.length < 2)
         {
            throw new Error("Invalid transform skill str in formation: " + str);
         }
         petEffectArr = arr[1].split("#");
         if(petEffectArr.length > 0 && info.transformSkillDefine == null)
         {
            throw new Error("No transform skill define, id: " + arr[0]);
         }
         petEffectArr.forEach(function(... rest):void
         {
            var _loc2_:String = rest[0];
            var _loc3_:Array = _loc2_.split(":");
            if(!info._effectMap.hasOwnProperty(_loc3_[0]))
            {
               info._effectMap[_loc3_[0]] = [];
            }
            var _loc4_:int = _loc3_.length > 1 ? int(parseInt(_loc3_[1])) : 0;
            if(_loc4_ < info.transformSkillDefine.effectCnt)
            {
               info._effectMap[_loc3_[0]].push(_loc4_);
               ++info._len;
            }
         });
         return info;
      }
      
      internal static function parseStr(param1:String, param2:FormationBase, param3:Array) : TransformSkillInfo
      {
         var _loc4_:TransformSkillInfo = new TransformSkillInfo();
         if(StringUtil.isNullOrEmpty(param1))
         {
            return _loc4_;
         }
         var _loc5_:Array = param1.split("$");
         var _loc6_:int = 0;
         while(_loc6_ < _loc5_.length)
         {
            _loc4_ = parse(_loc5_[_loc6_],param2);
            if(_loc4_.transformSkill > 0 && param3.indexOf(_loc4_._transformSkillDefine.skillType.value) >= 0)
            {
               return _loc4_;
            }
            _loc6_++;
         }
         return new TransformSkillInfo();
      }
      
      internal static function getTransformSkillFromObj(param1:Object) : int
      {
         if(param1.hasOwnProperty("transformSkill"))
         {
            return param1.transformSkill;
         }
         if(param1.hasOwnProperty("ts"))
         {
            return param1.ts;
         }
         return -1;
      }
      
      private static function cloneObj(param1:Object) : Object
      {
         var _loc3_:String = null;
         var _loc2_:Object = {};
         for(_loc3_ in param1)
         {
            _loc2_[_loc3_] = param1[_loc3_];
         }
         return _loc2_;
      }
      
      public function get transformer() : int
      {
         return this._transformer;
      }
      
      public function get transformSkill() : int
      {
         return this._transformSkill;
      }
      
      public function get effectLen() : int
      {
         return this._len;
      }
      
      public function get effectIsFull() : Boolean
      {
         return this._transformSkillDefine == null || this._transformSkillDefine.effectCnt <= this._len;
      }
      
      public function toString() : String
      {
         var _loc2_:String = null;
         var _loc3_:Array = null;
         var _loc4_:int = 0;
         if(this._transformSkill <= 0)
         {
            return "";
         }
         var _loc1_:Array = [];
         for(_loc2_ in this._effectMap)
         {
            if(!StringUtil.isNullOrEmpty(_loc2_))
            {
               _loc3_ = this._effectMap[_loc2_];
               for each(_loc4_ in _loc3_)
               {
                  _loc1_.push(_loc2_ + ":" + _loc4_);
               }
            }
         }
         return this._transformSkill + "&" + _loc1_.join("#");
      }
      
      public function petHasTransformEffect(param1:int) : Boolean
      {
         return this._effectMap != null && this._effectMap.hasOwnProperty(param1.toString()) && this._effectMap[param1.toString()] != null && this._effectMap[param1.toString()].length > 0;
      }
      
      public function petHasThisTransformEffect(param1:int, param2:int) : Boolean
      {
         return this.petHasTransformEffect(param1) && this._effectMap[param1.toString()].indexOf(param2) >= 0;
      }
      
      public function getTransformEffect(param1:int) : Array
      {
         if(this._effectMap == null || !this._effectMap.hasOwnProperty(param1.toString()))
         {
            return [];
         }
         return this._effectMap[param1.toString()];
      }
      
      public function getTransformEffectPet(param1:int) : int
      {
         var _loc2_:String = null;
         var _loc3_:Array = null;
         var _loc4_:int = 0;
         if(this._effectMap == null)
         {
            return -1;
         }
         for(_loc2_ in this._effectMap)
         {
            _loc3_ = this._effectMap[_loc2_];
            _loc4_ = _loc3_.length - 1;
            while(_loc4_ >= 0)
            {
               if(_loc3_[_loc4_] == param1)
               {
                  return int(_loc2_);
               }
               _loc4_--;
            }
         }
         return -1;
      }
      
      public function getAllTransformEffectPet() : Array
      {
         var _loc2_:String = null;
         if(this._effectMap == null)
         {
            return [];
         }
         var _loc1_:Array = [];
         for(_loc2_ in this._effectMap)
         {
            if(!StringUtil.isNullOrEmpty(_loc2_) && this._effectMap[_loc2_].length > 0)
            {
               _loc1_.push(int(_loc2_));
            }
         }
         return _loc1_;
      }
      
      public function getAllEffectIndexs() : Array
      {
         var _loc2_:String = null;
         var _loc3_:Array = null;
         var _loc1_:Array = [];
         for(_loc2_ in this._effectMap)
         {
            if(!StringUtil.isNullOrEmpty(_loc2_))
            {
               _loc3_ = this._effectMap[_loc2_];
               _loc1_ = _loc1_.concat(_loc3_);
            }
         }
         return _loc1_;
      }
      
      public function amendmentTransformer(param1:FormationBase, param2:Array) : void
      {
         var _loc3_:Object = null;
         var _loc4_:Array = null;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:String = null;
         if(this._transformSkill > 0)
         {
            _loc3_ = null;
            _loc4_ = param1.getPetSeries();
            _loc5_ = 0;
            while(_loc5_ < _loc4_.length)
            {
               _loc6_ = int(_loc4_[_loc5_]);
               if(_loc6_ > 0 && (_loc3_ = FormationBase.getPetFromArray(_loc6_,param2)) != null && getTransformSkillFromObj(_loc3_) == this._transformSkill)
               {
                  this._transformer = _loc6_;
                  break;
               }
               _loc5_++;
            }
            if(this._transformer > 0)
            {
               for(_loc7_ in this._effectMap)
               {
                  if(_loc4_.indexOf(int(_loc7_)) < 0)
                  {
                     delete this._effectMap[_loc7_];
                  }
               }
            }
         }
      }
      
      private function setTransformSkill(param1:int) : void
      {
         var _loc2_:IFormationService = null;
         this._transformSkill = param1;
         if(this._transformSkill > 0)
         {
            _loc2_ = ServiceContainer.getService(IFormationService);
            this._transformSkillDefine = _loc2_.getTransformSkillDefineById(this._transformSkill);
         }
      }
      
      public function get transformSkillDefine() : ITransformSkillDefine
      {
         return this._transformSkillDefine;
      }
      
      internal function addTransformEffect(param1:int, param2:int) : void
      {
         if(this._effectMap == null)
         {
            this._effectMap = {};
         }
         if(!this._effectMap.hasOwnProperty(param1.toString()))
         {
            this._effectMap[param1] = [];
         }
         else if(this._effectMap[param1].indexOf(param2) >= 0)
         {
            return;
         }
         this.deleteTransformEffectByEffect(param2);
         this._effectMap[param1].push(param2);
         ++this._len;
      }
      
      internal function deleteTransformEffect(param1:int, param2:int) : void
      {
         if(this._effectMap == null)
         {
            return;
         }
         if(!this._effectMap.hasOwnProperty(param1.toString()) || this._effectMap[param1.toString()] == null)
         {
            return;
         }
         var _loc3_:Array = this._effectMap[param1.toString()];
         var _loc4_:int = _loc3_.length - 1;
         while(_loc4_ >= 0)
         {
            if(_loc3_[_loc4_] == param2)
            {
               _loc3_.splice(_loc4_,1);
               this.decLen();
               break;
            }
            _loc4_--;
         }
      }
      
      internal function deleteTransformEffectByPetId(param1:int) : void
      {
         if(this._effectMap == null)
         {
            return;
         }
         if(!this._effectMap.hasOwnProperty(param1.toString()) || this._effectMap[param1.toString()] == null)
         {
            return;
         }
         this.decLen(this._effectMap[param1.toString()].length);
         delete this._effectMap[param1.toString()];
      }
      
      internal function deleteTransformEffectByEffect(param1:int) : void
      {
         var _loc2_:Array = null;
         var _loc3_:int = 0;
         if(this._effectMap == null)
         {
            return;
         }
         for each(_loc2_ in this._effectMap)
         {
            _loc3_ = _loc2_.length - 1;
            while(_loc3_ >= 0)
            {
               if(_loc2_[_loc3_] == param1)
               {
                  _loc2_.splice(_loc3_,1);
                  this.decLen();
               }
               _loc3_--;
            }
         }
      }
      
      internal function clone() : TransformSkillInfo
      {
         var _loc1_:TransformSkillInfo = new TransformSkillInfo();
         _loc1_._transformSkill = this._transformSkill;
         _loc1_._transformer = this._transformer;
         _loc1_._transformSkillDefine = this._transformSkillDefine;
         _loc1_._effectMap = this._effectMap == null ? {} : cloneObj(this._effectMap);
         _loc1_._len = this._len;
         return _loc1_;
      }
      
      internal function hasChange(param1:Array) : Boolean
      {
         var _loc3_:String = null;
         var _loc4_:int = 0;
         if(this._effectMap == null)
         {
            return false;
         }
         var _loc2_:Boolean = false;
         for(_loc3_ in this._effectMap)
         {
            _loc4_ = int(_loc3_);
            if(_loc4_ > 0 && param1.indexOf(_loc4_) < 0)
            {
               this.deleteTransformEffectByPetId(_loc4_);
               _loc2_ = true;
            }
         }
         return _loc2_;
      }
      
      private function decLen(param1:int = 1) : void
      {
         this._len -= param1;
         if(this._len < 0)
         {
            this._len = 0;
         }
      }
   }
}

