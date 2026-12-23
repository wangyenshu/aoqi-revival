// LATER: decompiled from the live library_util.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.vsp
{
   import com.fairygui.Controller;
   import com.fairygui.GComponent;
   
   public function FC(param1:GComponent, param2:Array = null, param3:Array = null) : Controller
   {
      var _loc5_:int = 0;
      var _loc7_:Controller = null;
      var _loc4_:Array = ["vs","mc","fr"];
      if(param2 != null && param2.length > 0)
      {
         _loc4_ = _loc4_.concat();
         _loc5_ = 0;
         while(_loc5_ < param2.length)
         {
            if(_loc4_.indexOf(param2[_loc5_]) == -1)
            {
               _loc4_.push(param2[_loc5_]);
            }
            _loc5_++;
         }
      }
      var _loc6_:Array = _loc4_;
      if(param3 != null && param3.length > 0)
      {
         _loc6_ = [];
         _loc5_ = 0;
         while(_loc5_ < _loc4_.length)
         {
            if(param3.indexOf(_loc4_[_loc5_]) == -1)
            {
               _loc6_.push(_loc4_[_loc5_]);
            }
            _loc5_++;
         }
      }
      _loc5_ = 0;
      while(_loc5_ < _loc6_.length)
      {
         _loc7_ = param1.getController(_loc6_[_loc5_]);
         if(_loc7_ != null)
         {
            return _loc7_;
         }
         _loc5_++;
      }
      return null;
   }
}

