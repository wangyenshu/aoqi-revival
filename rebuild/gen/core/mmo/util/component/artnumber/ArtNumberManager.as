// LATER: decompiled from the live library_util.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.util.component.artnumber
{
   import flash.display.MovieClip;
   
   public class ArtNumberManager
   {
      
      public function ArtNumberManager()
      {
         super();
      }
      
      public static function setNumber(param1:Array, param2:int, param3:Boolean = true, param4:Boolean = false) : void
      {
         var _loc11_:* = undefined;
         if(null == param1 || 0 == param1.length)
         {
            return;
         }
         var _loc5_:int = Math.pow(10,param1.length) - 1;
         if(param2 < 0 || param2 > _loc5_)
         {
            return;
         }
         var _loc6_:String = "" + param2;
         var _loc7_:MovieClip = null;
         var _loc8_:int = 0;
         var _loc9_:int = param1.length - _loc6_.length;
         _loc6_ = getZeros(_loc9_) + _loc6_;
         if(param4 == true && param3 == false)
         {
            _loc11_ = 0;
            while(_loc11_ < param1.length)
            {
               _loc7_ = param1[_loc11_] as MovieClip;
               if(_loc11_ + _loc9_ > param1.length - 1)
               {
                  _loc7_.gotoAndStop(10);
                  _loc7_.visible = false;
               }
               else
               {
                  _loc7_.visible = true;
                  _loc8_ = int(_loc6_.charAt(_loc9_ + _loc11_));
                  _loc8_ = _loc8_ == 0 ? 10 : _loc8_;
                  _loc7_.gotoAndStop(_loc8_);
               }
               _loc11_++;
            }
            return;
         }
         var _loc10_:int = 0;
         while(_loc10_ < param1.length)
         {
            _loc7_ = param1[_loc10_] as MovieClip;
            _loc8_ = int(_loc6_.charAt(_loc10_));
            _loc8_ = _loc8_ == 0 ? 10 : _loc8_;
            _loc7_.gotoAndStop(_loc8_);
            if(!param3 && _loc10_ < _loc9_)
            {
               _loc7_.visible = false;
            }
            else
            {
               _loc7_.visible = true;
            }
            _loc10_++;
         }
      }
      
      private static function getZeros(param1:int) : String
      {
         var _loc2_:String = "";
         var _loc3_:int = 0;
         while(_loc3_ < param1)
         {
            _loc2_ = _loc2_.concat("0");
            _loc3_++;
         }
         return _loc2_;
      }
   }
}

