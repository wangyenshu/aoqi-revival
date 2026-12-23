// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.clothes
{
   import mmo.region.Translator;
   
   public final class ClothesSuit
   {
      
      private var _suitId:int;
      
      private var _suitName:String;
      
      private var _clothesList:Array;
      
      private var _desc:String;
      
      private var _vipLvl:int;
      
      private var _packId:int;
      
      private var _poseType:int;
      
      private var _isManSuit:Boolean;
      
      private var _modelType:int;
      
      public function ClothesSuit(param1:int, param2:String, param3:Array, param4:String, param5:int = 0, param6:int = 0, param7:int = 0, param8:int = 0, param9:int = 0)
      {
         super();
         this._suitId = param1;
         this._suitName = param2;
         this._clothesList = param3;
         this._desc = param4;
         this._vipLvl = param5;
         this._packId = param6;
         this._poseType = param7;
         this._isManSuit = param8;
         this._modelType = param9;
      }
      
      public function get isManSuit() : Boolean
      {
         return this._isManSuit == 0;
      }
      
      public function get suitId() : int
      {
         return this._suitId;
      }
      
      public function get suitName() : String
      {
         return Translator.translate(this._suitName);
      }
      
      public function get clothesList() : Array
      {
         return this._clothesList;
      }
      
      public function get desc() : String
      {
         return this._desc;
      }
      
      public function get vipLvl() : int
      {
         return this._vipLvl;
      }
      
      public function get packId() : int
      {
         return this._packId;
      }
      
      public function get poseType() : int
      {
         return this._poseType;
      }
      
      public function get modelType() : int
      {
         return this._modelType;
      }
   }
}

