// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.globalfunctions
{
   import flash.utils.getQualifiedClassName;
   
   public function V2A(param1:*) : Array
   {
      var _loc3_:Vector.<int> = null;
      var _loc4_:Array = null;
      var _loc5_:Vector.<uint> = null;
      var _loc6_:Array = null;
      var _loc7_:Vector.<Number> = null;
      var _loc8_:Array = null;
      var _loc9_:Vector.<*> = null;
      var _loc10_:Array = null;
      var _loc2_:int = 0;
      if(param1 is Vector.<int>)
      {
         _loc3_ = param1 as Vector.<int>;
         _loc4_ = new Array(_loc3_.length);
         _loc2_ = 0;
         while(_loc2_ < _loc3_.length)
         {
            _loc4_[_loc2_] = _loc3_[_loc2_];
            _loc2_++;
         }
         return _loc4_;
      }
      if(param1 is Vector.<uint>)
      {
         _loc5_ = param1 as Vector.<uint>;
         _loc6_ = new Array(_loc5_.length);
         _loc2_ = 0;
         while(_loc2_ < _loc5_.length)
         {
            _loc6_[_loc2_] = _loc5_[_loc2_];
            _loc2_++;
         }
         return _loc6_;
      }
      if(param1 is Vector.<Number>)
      {
         _loc7_ = param1 as Vector.<Number>;
         _loc8_ = new Array(_loc7_.length);
         _loc2_ = 0;
         while(_loc2_ < _loc7_.length)
         {
            _loc8_[_loc2_] = _loc7_[_loc2_];
            _loc2_++;
         }
         return _loc8_;
      }
      if(param1 is Vector.<*>)
      {
         _loc9_ = param1 as Vector.<*>;
         _loc10_ = new Array(_loc9_.length);
         _loc2_ = 0;
         while(_loc2_ < _loc9_.length)
         {
            _loc10_[_loc2_] = _loc9_[_loc2_];
            _loc2_++;
         }
         return _loc10_;
      }
      throw new Error("Vector cast error, type: " + getQualifiedClassName(param1));
   }
}

