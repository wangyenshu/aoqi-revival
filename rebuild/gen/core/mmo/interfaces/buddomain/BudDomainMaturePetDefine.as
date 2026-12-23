// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.buddomain
{
   public class BudDomainMaturePetDefine
   {
      
      private var _raceId:int = 0;
      
      private var _qualityType:int = 0;
      
      private var _outputTypes:String = "";
      
      private var _output:String = "";
      
      private var _salePrice:int = 100;
      
      private var _desc:String = "";
      
      private var _judgeFailRate:Number = 0;
      
      private var _judgeFailPrice:int = 0;
      
      public function BudDomainMaturePetDefine(param1:int, param2:int, param3:String, param4:String, param5:Number, param6:int, param7:int, param8:String)
      {
         super();
         this._raceId = param1;
         this._qualityType = param2;
         this._outputTypes = param3;
         this._output = param4;
         this._salePrice = param7;
         this._desc = param8;
         this._judgeFailRate = param5;
         this._judgeFailPrice = param6;
      }
      
      public function get judgeFailRate() : Number
      {
         return this._judgeFailRate;
      }
      
      public function get judgeFailPrice() : int
      {
         return this._judgeFailPrice;
      }
      
      public function get raceId() : int
      {
         return this._raceId;
      }
      
      public function get qualityType() : int
      {
         return this._qualityType;
      }
      
      public function get outputTypes() : String
      {
         return this._outputTypes;
      }
      
      public function get outputTypesArray() : Array
      {
         return this._outputTypes.split("#");
      }
      
      public function get output() : String
      {
         return this._output;
      }
      
      public function get outputs() : Array
      {
         return this._output.split("#");
      }
      
      public function get salePrice() : int
      {
         return this._salePrice;
      }
      
      public function get desc() : String
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:String = null;
         var _loc1_:String = "可转化出";
         for each(_loc2_ in this.outputTypesArray)
         {
            _loc3_ = this.outputTypesArray.indexOf(_loc2_.toString());
            _loc4_ = this.outputs[_loc3_];
            _loc1_ += _loc4_;
            switch(_loc2_)
            {
               case BudDomainMaturePetOutputTypes.Exp:
                  _loc1_ += "经验，";
                  break;
               case BudDomainMaturePetOutputTypes.Ability:
                  _loc1_ += "学习力，";
            }
         }
         _loc1_ = _loc1_.substring(0,_loc1_.length - 1);
         return _loc1_ + "。";
      }
   }
}

