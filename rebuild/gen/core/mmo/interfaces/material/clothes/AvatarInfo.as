// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.clothes
{
   public class AvatarInfo
   {
      
      private var _clothes:Array = new Array();
      
      private var _modelType:int = 0;
      
      public function AvatarInfo()
      {
         super();
         this._clothes = [];
      }
      
      public function setAvatarInfoWithString(param1:String) : void
      {
         var _loc2_:Array = AvatarInfoUtils.parseAvatarInfo(param1);
         this.setAvatarInfoWithItemList(_loc2_);
      }
      
      public function setAvatarInfoWithItemList(param1:Array) : void
      {
         var _loc2_:UserClothes = null;
         var _loc3_:Clothes = null;
         this._clothes = [];
         for each(_loc2_ in param1)
         {
            if(_loc2_.isWearing())
            {
               this._clothes.push(_loc2_);
            }
            _loc3_ = _loc2_.material as Clothes;
            if(Boolean(_loc3_) && _loc3_.modelType == ClothesModelType.POPULAR_MODEL)
            {
               this._modelType = ClothesModelType.POPULAR_MODEL;
            }
         }
      }
      
      public function getClothes() : Array
      {
         return this._clothes;
      }
      
      public function setClothes(param1:Array) : void
      {
         this._clothes = param1;
      }
      
      public function getModelType() : int
      {
         return this._modelType;
      }
      
      public function setModelType(param1:int) : void
      {
         this._modelType = param1;
      }
      
      public function clone() : AvatarInfo
      {
         var _loc1_:AvatarInfo = new AvatarInfo();
         _loc1_.setClothes(this.getClothes().concat());
         _loc1_.setModelType(this.getModelType());
         return _loc1_;
      }
      
      public function toString() : String
      {
         var _loc4_:UserClothes = null;
         var _loc1_:String = "";
         var _loc2_:int = 0;
         var _loc3_:int = int(this._clothes.length);
         while(_loc2_ < _loc3_)
         {
            if(_loc2_ > 0)
            {
               _loc1_ += ";";
            }
            _loc4_ = this._clothes[_loc2_] as UserClothes;
            _loc1_ += _loc4_.materialId;
            _loc2_++;
         }
         return _loc1_;
      }
      
      public function filterParts(param1:Array) : AvatarInfo
      {
         var _loc3_:ClothesParts = null;
         var _loc2_:int = this._clothes.length - 1;
         while(_loc2_ >= 0)
         {
            for each(_loc3_ in (this._clothes[_loc2_] as UserClothes).getParts())
            {
               if(param1.indexOf(_loc3_.clothesPos) != -1)
               {
                  this._clothes.splice(_loc2_,1);
                  break;
               }
            }
            _loc2_--;
         }
         return this;
      }
   }
}

