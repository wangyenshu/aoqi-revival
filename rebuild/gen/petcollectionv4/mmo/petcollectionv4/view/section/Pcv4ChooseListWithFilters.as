// LATER: decompiled from the live petcollectionv4/petcollection.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.petcollectionv4.view.section
{
   import com.fairygui.GComponent;
   import mmo.interfaces.petcollection.IPetRaceFilter;
   import mmo.petcollectionv4.filter.Pcv4RaceFilter;
   import mmo.petcollectionv4.filter.checker.ExtinctionChecker;
   import mmo.petcollectionv4.filter.checker.IBehalfChecker;
   import mmo.petcollectionv4.filter.checker.PossessionChecker;
   import mmo.petcollectionv4.filter.checker.PossessionNotChecker;
   import mmo.petcollectionv4.model.Pcv4Behalf;
   import mmo.petcollectionv4.view.section.unit.Pcv4TextSearchFilterUnit;
   
   public class Pcv4ChooseListWithFilters extends Pcv4ChooseList
   {
      
      private var _raceFilter:IPetRaceFilter;
      
      private var _filterCheckboxes:Array;
      
      private var _F_TextSearch:Pcv4TextSearchFilterUnit;
      
      public function Pcv4ChooseListWithFilters(param1:GComponent, param2:Function, param3:Vector.<Pcv4Behalf>)
      {
         super(param1,param2,param3);
      }
      
      override protected function initClickMap(param1:Object) : void
      {
         var map:Object = param1;
         super.initClickMap(map);
         map["~_I~btnToggle"] = function(param1:int):void
         {
            var _loc2_:IBehalfChecker = _filterCheckboxes[param1];
            _loc2_.clickNext();
            filter();
            updateCheckbox(param1);
         };
      }
      
      override protected function initComponents() : void
      {
         this.initFilters();
         this.filter();
         super.initComponents();
         this._filterCheckboxes.forEach(function(param1:IBehalfChecker, param2:int, ... rest):void
         {
            res.setText(["spCheckBox_" + param2,"txtName"],param1.name);
            updateCheckbox(param2);
         });
      }
      
      private function initFilters() : void
      {
         this._raceFilter = new Pcv4RaceFilter(res.getChild("spRaceFilter"),this.filter);
         this._filterCheckboxes = [];
         this._filterCheckboxes.push(new ExtinctionChecker());
         this._filterCheckboxes.push(new PossessionChecker());
         this._filterCheckboxes.push(new PossessionNotChecker());
         this._F_TextSearch = new Pcv4TextSearchFilterUnit(res.getChild("spNameInput"),this.onNameSearch);
      }
      
      private function onNameSearch(param1:String) : void
      {
         this.filter();
      }
      
      private function filter() : void
      {
         _afterSource = [];
         _sourceV.forEach(function(param1:Pcv4Behalf, ... rest):void
         {
            var _loc3_:int = 0;
            var _loc4_:IBehalfChecker = null;
            if(!_raceFilter.isAcceptable(param1.raceId))
            {
               return;
            }
            _loc3_ = 0;
            while(_loc3_ < _filterCheckboxes.length)
            {
               _loc4_ = _filterCheckboxes[_loc3_];
               if(!_loc4_.output(param1))
               {
                  return;
               }
               _loc3_++;
            }
            if(!_F_TextSearch.accept(param1))
            {
               return;
            }
            _afterSource.push(param1);
         });
         if(Boolean(_pageComS))
         {
            _pageComS.updateData(_afterSource,countPage(_afterSource,_linkedBehalf),true);
            refreshContents(true);
         }
      }
      
      private function updateCheckbox(param1:int) : void
      {
         var _loc2_:IBehalfChecker = this._filterCheckboxes[param1];
         res.setFrame("spCheckBox_" + param1,_loc2_.selectedIndex + 1);
      }
      
      override public function dispose() : void
      {
         if(Boolean(this._raceFilter) && this._raceFilter is Pcv4RaceFilter)
         {
            (this._raceFilter as Pcv4RaceFilter).dispose();
         }
         if(Boolean(this._F_TextSearch))
         {
            this._F_TextSearch.dispose();
            this._F_TextSearch = null;
         }
         this._raceFilter = null;
         this._filterCheckboxes = null;
         super.dispose();
      }
   }
}

