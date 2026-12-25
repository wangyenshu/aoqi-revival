// LATER: decompiled from the live interact/interacthelper (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.interacthelper.filter
{
   import flash.display.Sprite;
   
   public class JobFilter extends BaseFilterImpl
   {
      
      private static const JOB_FILTER_WITHOUT_CLOSE:String = "mmo.interacthelper.JobFilterWithoutClose";
      
      private static const JOB_FILTER_WITH_CLOSE:String = "mmo.interacthelper.JobFilterWithClose";
      
      public function JobFilter(param1:Boolean, param2:Function, param3:Sprite, param4:Function, param5:Function, param6:int = 0, param7:Boolean = false, param8:Number = 0, param9:Number = 0)
      {
         super(param1,param2,param3,param4,param5,param6,param7,param8,param9);
      }
      
      override protected function getCls() : String
      {
         return _isWithClose ? JOB_FILTER_WITH_CLOSE : JOB_FILTER_WITHOUT_CLOSE + _resType;
      }
      
      override protected function getUrl() : String
      {
         return "interact/filterjob_res";
      }
   }
}

