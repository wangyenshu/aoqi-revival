// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.dialog.common.strategy.info
{
   import mmo.common.dialog.common.strategy.DialogStrategyParams;
   import mmo.common.dialog.common.strategy.NumCountNewStrategy;
   
   public class NumCountNewStrategy_Params extends DialogStrategyParams
   {
      
      public var maxValue:int;
      
      public var minValue:int;
      
      public var value:int;
      
      public var isApplyGray:Boolean = true;
      
      public var margin:int = 1;
      
      public var updateFunc:Function = null;
      
      public function NumCountNewStrategy_Params()
      {
         super();
      }
      
      override public function get interfacesCls() : Class
      {
         return NumCountNewStrategy;
      }
   }
}

