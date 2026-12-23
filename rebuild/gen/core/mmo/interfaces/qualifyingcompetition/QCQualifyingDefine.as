// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.qualifyingcompetition
{
   import mmo.region.Translator;
   
   public class QCQualifyingDefine
   {
      
      public static const None:QCQualifyingDefine = new QCQualifyingDefine(0,"",[0],"#FFFFFF");
      
      public static const Silver_Division_3:QCQualifyingDefine = new QCQualifyingDefine(1,"白银3",[1,2,3],"#99B9FF");
      
      public static const Silver_Division_2:QCQualifyingDefine = new QCQualifyingDefine(2,"白银2",[4,5,6],"#99B9FF");
      
      public static const Silver_Division_1:QCQualifyingDefine = new QCQualifyingDefine(3,"白银1",[7,8,9],"#99B9FF");
      
      public static const Gold_Division_3:QCQualifyingDefine = new QCQualifyingDefine(4,"黄金3",[10,11,12],"#F9E470");
      
      public static const Gold_Division_2:QCQualifyingDefine = new QCQualifyingDefine(5,"黄金2",[13,14,15],"#F9E470");
      
      public static const Gold_Division_1:QCQualifyingDefine = new QCQualifyingDefine(6,"黄金1",[16,17,18],"#F9E470");
      
      public static const Diamond_Division_4:QCQualifyingDefine = new QCQualifyingDefine(7,"钻石4",[19,20,21],"#FFFFFF");
      
      public static const Diamond_Division_3:QCQualifyingDefine = new QCQualifyingDefine(8,"钻石3",[22,23,24],"#FFFFFF");
      
      public static const Diamond_Division_2:QCQualifyingDefine = new QCQualifyingDefine(9,"钻石2",[25,26,27],"#FFFFFF");
      
      public static const Diamond_Division_1:QCQualifyingDefine = new QCQualifyingDefine(10,"钻石1",[28,29,30],"#FFFFFF");
      
      public static const Legendary_Division:QCQualifyingDefine = new QCQualifyingDefine(11,"传说",[31],"#F74541");
      
      public static const King_Division:QCQualifyingDefine = new QCQualifyingDefine(12,"王者",[31],"#f62af9");
      
      private var _id:int;
      
      private var _rankName:String;
      
      private var _starRange:Array;
      
      private var _titleColor:String;
      
      public function QCQualifyingDefine(param1:int, param2:String, param3:Array, param4:String)
      {
         super();
         this._id = param1;
         this._rankName = param2;
         this._starRange = param3;
         this._titleColor = param4;
      }
      
      public static function isBronzeDivision(param1:int) : Boolean
      {
         return param1 >= 1 && param1 <= 3;
      }
      
      public static function isSilverDivision(param1:int) : Boolean
      {
         return param1 >= 1 && param1 <= 9;
      }
      
      public static function isGoldDivision(param1:int) : Boolean
      {
         return param1 >= 10 && param1 <= 18;
      }
      
      public static function isPlatnumDivision(param1:int) : Boolean
      {
         return param1 >= 37 && param1 <= 48;
      }
      
      public static function isDiamondDivision(param1:int) : Boolean
      {
         return param1 >= 19 && param1 <= 30;
      }
      
      public static function isLegendaryDivision(param1:int) : Boolean
      {
         return param1 >= 31;
      }
      
      public static function calRank(param1:int, param2:Boolean = false) : QCQualifyingDefine
      {
         var _loc4_:QCQualifyingDefine = null;
         var _loc3_:Array = [None,QCQualifyingDefine.Silver_Division_3,QCQualifyingDefine.Silver_Division_2,QCQualifyingDefine.Silver_Division_1,QCQualifyingDefine.Gold_Division_3,QCQualifyingDefine.Gold_Division_2,QCQualifyingDefine.Gold_Division_1,QCQualifyingDefine.Diamond_Division_4,QCQualifyingDefine.Diamond_Division_3,QCQualifyingDefine.Diamond_Division_2,QCQualifyingDefine.Diamond_Division_1,QCQualifyingDefine.Legendary_Division];
         for each(_loc4_ in _loc3_)
         {
            if(_loc4_.starRange.indexOf(param1) != -1)
            {
               if(_loc4_ == QCQualifyingDefine.Legendary_Division)
               {
                  return param2 ? QCQualifyingDefine.King_Division : QCQualifyingDefine.Legendary_Division;
               }
               return _loc4_;
            }
         }
         throw new Error("can not find define, stars=" + param1);
      }
      
      public static function isMaxStar(param1:int) : Boolean
      {
         return isLegendaryDivision(param1);
      }
      
      public static function isBelowDiamondRank(param1:int) : Boolean
      {
         return param1 <= QCQualifyingDefine.Diamond_Division_4.starRange[0];
      }
      
      public function get titleColor() : String
      {
         return this._titleColor;
      }
      
      public function get starRange() : Array
      {
         return this._starRange;
      }
      
      public function get rankName() : String
      {
         return Translator.translate(this._rankName);
      }
      
      public function get id() : int
      {
         return this._id;
      }
   }
}

