// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.formation
{
   import flash.utils.getQualifiedClassName;
   public class Formation extends FormationBase
   {
      
      public var isPsChange:Boolean;
      
      public var isAutoFormationV3:Boolean;
      
      private var _planId:int = 0;
      
      private var _name:String = "";
      
      public function Formation(param1:int, param2:int, param3:String, param4:Number = 0, param5:int = 0, param6:Boolean = false, param7:int = 0, param8:String = "")
      {
         super();
         this.fill(param1,param2 > 0 ? param2 : 10,param3,param4,param5,true,param7,param8);
         if(param2 > 0 && getQualifiedClassName(this).indexOf("MyFormation") >= 0)
         {
            FormationDefine.playerLevels[param1] = param2;
         }
      }
      
      public static function create(param1:Object) : Formation
      {
         var _loc3_:Object = null;
         var _loc2_:int = int(param1["id"]);
         var _loc4_:String = param1["ps"];
         var _loc0_:int = param1["lv"] != null && int(param1["lv"]) > 0 ? int(param1["lv"]) : 10;
         FormationDefine.playerLevels[_loc2_] = _loc0_;
         var _loc5_:Formation = new Formation(_loc2_,_loc0_,_loc4_);
         _loc5_._petArray = getValue(["pets","cl"],param1);
         _loc3_ = getValue(["heroSkill","hs"],param1);
         _loc5_._heroSkill = _loc3_ == null ? 0 : int(_loc3_);
         _loc3_ = getValue(["psychicsSkill","pcs"],param1);
         _loc5_._psychicsSkill = _loc3_ == null ? 0 : int(_loc3_);
         _loc3_ = getValue(["transformSkill","tsd"],param1);
         if(_loc3_ is String)
         {
            _loc5_._transformSkillInfo = TransformSkillInfo.parseStr(_loc3_ as String,_loc5_,[0,1]);
            _loc5_._selfTransformSkillInfo = TransformSkillInfo.parseStr(_loc3_ as String,_loc5_,[2]);
         }
         else
         {
            _loc5_._transformSkillInfo = TransformSkillInfo.parse(_loc3_,_loc5_);
            _loc5_._selfTransformSkillInfo = TransformSkillInfo.parse("",_loc5_);
         }
         _loc5_.transformEffect();
         _loc3_ = getValue(["p"],param1);
         _loc5_._planId = _loc3_ == null ? 0 : int(_loc3_);
         _loc3_ = getValue(["n"],param1);
         _loc5_._name = _loc3_ == null ? "" : _loc3_.toString();
         _loc3_ = getValue(["addpi"],param1);
         _loc5_._affixAttributeId = _loc3_ == null ? 0 : int(_loc3_);
         return _loc5_;
      }
      
      public static function createEmptyFormation(param1:int, param2:int, param3:Boolean) : Formation
      {
         var _loc4_:FormationDefine = FormationImageConfig.getDefine(param1);
         return new Formation(param1,10,_loc4_.getEmptyPs(),0,0,true);
      }
      
      public static function buildFormationFromCacheObj(param1:Object) : Formation
      {
         var _loc2_:int = int(param1["formationId"]);
         var _loc3_:String = param1["formationPs"];
         var _loc4_:Number = Number(param1["coolTime"]);
         var _loc5_:int = int(param1["heroSkill"]);
         var _loc6_:int = int(param1["psychicsSkill"]);
         var _loc7_:String = param1["transformSkill"];
         var _loc8_:Formation = new Formation(_loc2_,10,_loc3_,_loc4_,_loc5_,true,_loc6_,_loc7_);
         _loc8_.planId = param1.hasOwnProperty("p") ? int(param1["p"]) : 0;
         _loc8_.name = param1.hasOwnProperty("n") ? param1["n"] : "";
         _loc8_.affixAttributeId = param1.hasOwnProperty("addpi") ? int(param1["addpi"]) : 0;
         return _loc8_;
      }
      
      public static function petSeriesId2PetId(param1:int) : int
      {
         return FormationBase.petSeriesId2PetId(param1);
      }
      
      public static function extPoint2PetSeriesId(param1:int) : int
      {
         return FormationBase.extPoint2PetSeriesId(param1);
      }
      
      private function fill(param1:int, param2:int, param3:String, param4:Number, param5:int, param6:Boolean, param7:int, param8:String) : void
      {
         this._id = param1;
         this._ps = param3;
         this._heroSkill = param5;
         this._psychicsSkill = param7;
         this._transformSkillInfo = TransformSkillInfo.parseStr(param8,this,[0,1]);
         this._selfTransformSkillInfo = TransformSkillInfo.parseStr(param8,this,[2]);
         transformEffect();
      }
      
      public function set id(param1:int) : void
      {
         _id = param1;
      }
      
      public function get define() : FormationDefine
      {
         return FormationImageConfig.getDefine(id);
      }
      
      public function get planId() : int
      {
         return this._planId;
      }
      
      public function set planId(param1:int) : void
      {
         this._planId = param1;
      }
      
      public function get name() : String
      {
         return this._name == "" && Boolean(this.define) ? this.define.name : this._name;
      }
      
      public function set name(param1:String) : void
      {
         this._name = param1;
      }
      
      public function set ps(param1:String) : void
      {
         if(_ps == param1)
         {
            return;
         }
         this._ps = param1;
         var _loc2_:Array = getPetSeries();
         if(canTransformSkillEffect)
         {
            if(_transformSkillInfo.transformer > 0 && _loc2_.indexOf(_transformSkillInfo.transformer) < 0)
            {
               resetTransformSkill();
            }
            else if(_transformSkillInfo.hasChange(_loc2_))
            {
               transformEffect();
            }
         }
         this.isPsChange = true;
      }
      
      public function set heroSkill(param1:int) : void
      {
         if(_heroSkill == param1)
         {
            return;
         }
         this._heroSkill = param1;
         this.isPsChange = true;
      }
      
      public function set psychicsSkill(param1:int) : void
      {
         if(_psychicsSkill == param1)
         {
            return;
         }
         this._psychicsSkill = param1;
         this.isPsChange = true;
      }
      
      public function set transformSkillStr(param1:String) : void
      {
         if(transformSkillToString() == param1)
         {
            return;
         }
         this._transformSkillInfo = TransformSkillInfo.parseStr(param1,this,[0,1]);
         this._selfTransformSkillInfo = TransformSkillInfo.parseStr(param1,this,[2]);
         this.isPsChange = true;
      }
      
      public function get advanced() : Boolean
      {
         return true;
      }
      
      public function set coolTime(param1:Number) : void
      {
      }
      
      public function get coolTime() : Number
      {
         return 0;
      }
      
      public function getFormationAttribute() : String
      {
         var _loc1_:FormationDefine = FormationImageConfig.getDefine(this.id);
         if(this.advanced)
         {
            return _loc1_.advancedAttribute;
         }
         return _loc1_.attribute;
      }
      
      override protected function afterPsChange() : void
      {
         this.isPsChange = true;
      }
      
      override protected function afterTransformSkillChange() : void
      {
         this.isPsChange = true;
      }
      
      public function clone() : Formation
      {
         var _loc2_:String = null;
         var _loc1_:Formation = new Formation(id,level,_ps,0,_heroSkill,this.advanced,_psychicsSkill);
         _loc1_.isAutoFormationV3 = this.isAutoFormationV3;
         _loc1_.petArray = petArray;
         _loc1_.summonedPetPos = this.summonedPetPos;
         _loc1_.normalPetPos = this.normalPetPos;
         _loc1_._extraArray = _extraArray == null ? null : _extraArray.concat();
         _loc1_._transformSkillInfo = _transformSkillInfo == null ? null : _transformSkillInfo.clone();
         _loc1_._selfTransformSkillInfo = _selfTransformSkillInfo == null ? null : _selfTransformSkillInfo.clone();
         if(Boolean(_attrMap))
         {
            _loc1_._attrMap = {};
            for(_loc2_ in _attrMap)
            {
               _loc1_._attrMap[_loc2_] = _attrMap[_loc2_];
            }
         }
         _loc1_.planId = this.planId;
         _loc1_.name = this.name;
         _loc1_.affixAttributeId = affixAttributeId;
         return _loc1_;
      }
      
      public function cloneEmpty() : Formation
      {
         var _loc1_:Formation = new Formation(id,level,this.define.getEmptyPs(),0,0,this.advanced,0);
         _loc1_.summonedPetPos = this.summonedPetPos;
         _loc1_.normalPetPos = this.normalPetPos;
         return _loc1_;
      }
      
      public function copyFrom(param1:Formation, param2:Boolean = true) : void
      {
         var _loc3_:String = null;
         this.isAutoFormationV3 = param1.isAutoFormationV3;
         _ps = param1.ps;
         _heroSkill = param1.heroSkill;
         _psychicsSkill = param1.psychicsSkill;
         if(param2)
         {
            petArray = param1.petArray;
         }
         _transformSkillInfo = param1._transformSkillInfo == null ? null : param1._transformSkillInfo.clone();
         _selfTransformSkillInfo = param1._selfTransformSkillInfo == null ? null : param1._selfTransformSkillInfo.clone();
         if(Boolean(param1._attrMap))
         {
            _attrMap = {};
            for(_loc3_ in param1._attrMap)
            {
               _attrMap[_loc3_] = param1._attrMap[_loc3_];
            }
         }
         this._extraArray = param1._extraArray == null ? null : param1._extraArray.concat();
         this.summonedPetPos = param1.summonedPetPos;
         this.normalPetPos = param1.normalPetPos;
         this.affixAttributeId = param1.affixAttributeId;
      }
      
      public function toCacheObj() : Object
      {
         var _loc1_:Object = {};
         _loc1_["formationId"] = id;
         _loc1_["formationPs"] = _ps;
         _loc1_["coolTime"] = 0;
         _loc1_["isPsChange"] = this.isPsChange;
         _loc1_["heroSkill"] = _heroSkill;
         _loc1_["psychicsSkill"] = _psychicsSkill;
         _loc1_["transformSkill"] = transformSkillToString();
         _loc1_["p"] = this._planId;
         _loc1_["n"] = this._name;
         _loc1_["addpi"] = _affixAttributeId;
         return _loc1_;
      }
      
      public function fillFromCacheObj(param1:Object) : void
      {
         this.fill(param1["formationId"],10,param1["formationPs"],param1["coolTime"],param1["heroSkill"],true,param1["psychicsSkill"],param1["transformSkill"]);
      }
      
      override public function get summonedPetPos() : Array
      {
         if(Boolean(this.define) && this.define.summoneeOccupied)
         {
            return normalPetPos;
         }
         return super.summonedPetPos;
      }
   }
}

