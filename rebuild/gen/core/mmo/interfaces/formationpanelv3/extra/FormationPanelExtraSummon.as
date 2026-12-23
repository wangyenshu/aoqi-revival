// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.formationpanelv3.extra
{
   public class FormationPanelExtraSummon
   {
      
      private var _obj:Object;
      
      private var _summoneeIndividual:Boolean = false;
      
      public function FormationPanelExtraSummon()
      {
         super();
         this._obj = {};
      }
      
      public static function createByObj(param1:Object) : FormationPanelExtraSummon
      {
         var _loc2_:FormationPanelExtraSummon = new FormationPanelExtraSummon();
         _loc2_._obj = param1;
         return _loc2_;
      }
      
      public static function createEmpty() : FormationPanelExtraSummon
      {
         return new FormationPanelExtraSummon();
      }
      
      public function forEachRelation(param1:Function) : void
      {
         var _loc2_:String = null;
         for(_loc2_ in this._obj)
         {
            param1.apply(null,[parseInt(_loc2_),this._obj[_loc2_]]);
         }
      }
      
      public function get summoneeIndividual() : Boolean
      {
         return this._summoneeIndividual;
      }
      
      public function setIndividual() : FormationPanelExtraSummon
      {
         this._summoneeIndividual = true;
         return this;
      }
   }
}

