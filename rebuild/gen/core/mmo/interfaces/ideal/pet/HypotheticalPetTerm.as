// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.ideal.pet
{
   import com.adobe.utils.StringUtil;
   
   public class HypotheticalPetTerm implements IIdealPetTerm
   {
      
      private var _eraTemplate:IdealPetEraTemplate;
      
      private var _effective:Boolean;
      
      public function HypotheticalPetTerm()
      {
         super();
         this._effective = false;
      }
      
      public function init(param1:IdealPetEraTemplate, param2:String) : IIdealPetTerm
      {
         this._eraTemplate = param1;
         this._effective = !StringUtil.isNullOrEmpty(param2);
         if(this.effective)
         {
            this.setData(param2);
         }
         return this;
      }
      
      protected function setData(param1:String) : void
      {
      }
      
      protected function get eraTemplate() : IdealPetEraTemplate
      {
         return this._eraTemplate;
      }
      
      public function get effective() : Boolean
      {
         return this._effective;
      }
      
      public function fillObject(param1:Object) : void
      {
      }
   }
}

