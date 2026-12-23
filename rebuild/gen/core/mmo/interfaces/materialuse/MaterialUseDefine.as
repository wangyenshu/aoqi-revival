// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.materialuse
{
   public class MaterialUseDefine
   {
      
      private var _typeId:int;
      
      private var _id:int;
      
      private var _name:String;
      
      private var _useType:int;
      
      private var _useParam:String;
      
      private var _cd:int;
      
      private var _desc:String;
      
      private var _confirmMessage:String;
      
      private var _notifyMessage:String;
      
      private var _extData:String;
      
      private var _validator:IMaterialUseValidator;
      
      public function MaterialUseDefine()
      {
         super();
      }
      
      public static function parseFromXml(param1:XML) : MaterialUseDefine
      {
         var _loc2_:MaterialUseDefine = new MaterialUseDefine();
         _loc2_._typeId = int(param1.@typeId);
         _loc2_._id = int(param1.@id);
         _loc2_._name = String(param1.@nm);
         _loc2_._useType = int(param1.@useType);
         _loc2_._useParam = String(param1.@useParam);
         _loc2_._cd = int(param1.@cd);
         _loc2_._desc = String(param1.@desc);
         _loc2_._confirmMessage = String(param1.@confirm);
         _loc2_._notifyMessage = String(param1.@notify);
         _loc2_._extData = param1.@extData;
         return _loc2_;
      }
      
      public function get typeId() : int
      {
         return this._typeId;
      }
      
      public function get id() : int
      {
         return this._id;
      }
      
      public function get name() : String
      {
         return this._name;
      }
      
      public function get useType() : int
      {
         return this._useType;
      }
      
      public function get useParam() : String
      {
         return this._useParam;
      }
      
      public function get cd() : int
      {
         return this._cd;
      }
      
      public function get desc() : String
      {
         return this._desc;
      }
      
      public function get confirmMessage() : String
      {
         return this._confirmMessage;
      }
      
      public function get notifyMessage() : String
      {
         return this._notifyMessage;
      }
      
      public function get extData() : String
      {
         return this._extData;
      }
      
      public function set validator(param1:IMaterialUseValidator) : void
      {
         this._validator = param1;
      }
      
      public function validateUse(param1:*, param2:int = 1) : Boolean
      {
         if(this._validator == null)
         {
            return true;
         }
         return this._validator.validateUseMaterial(this,param1,param2);
      }
   }
}

