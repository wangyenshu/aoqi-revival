// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.tips
{
   import flash.display.InteractiveObject;
   
   public class TipsInfoComplexByRes extends TipsInfoComplex
   {
      
      private var res:String;
      
      public function TipsInfoComplexByRes(param1:InteractiveObject, param2:String, param3:String, param4:String, param5:uint, param6:int)
      {
         super(param1,param2,param3,param5,param6);
         this.res = param4;
      }
      
      override public function get resClassName() : String
      {
         return this.res;
      }
   }
}

