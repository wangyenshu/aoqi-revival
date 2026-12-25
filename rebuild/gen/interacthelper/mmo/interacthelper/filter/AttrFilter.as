// LATER: decompiled from the live interact/interacthelper (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.interacthelper.filter
{
   import flash.display.Sprite;
   
   public class AttrFilter extends BaseFilterImpl
   {
      
      private static const ATTR_FILTER_WITHOUT_CLOSE:String = "mmo.interacthelper.AttributeFilterWithoutClose";
      
      private static const ATTR_FILTER_WITH_CLOSE:String = "mmo.interacthelper.AttributeFilterWithClose";
      
      public function AttrFilter(param1:Boolean, param2:Function, param3:Sprite, param4:Function, param5:Function, param6:int = 0, param7:Boolean = false, param8:Number = 0, param9:Number = 0)
      {
         super(param1,param2,param3,param4,param5,param6,param7,param8,param9);
      }
      
      override protected function getCls() : String
      {
         return _isWithClose ? ATTR_FILTER_WITH_CLOSE : ATTR_FILTER_WITHOUT_CLOSE + _resType;
      }
      
      override protected function getUrl() : String
      {
         return "interact/filterattr_res";
      }
   }
}

