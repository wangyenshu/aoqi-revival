// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.battlebackground
{
   import mmo.common.aoqi.core.AQPanel;
   import mmo.common.dialog.common.strategy.PageComponentStrategy;
   import mmo.interfaces.changepetskin.IChangePetSkinService;
   import mmo.interfaces.material.battlebackground.BattleBackground;
   import mmo.interfaces.pet.data.IPetDataService;
   import mmo.play.globalfunctions.forSvc;
   
   internal class BattleBackgroundPetListPanel extends AQPanel
   {
      
      private static const CELLS_PER_PAGE:int = 15;
      
      private var _pageComS:PageComponentStrategy;
      
      private var _bgData:BattleBackground;
      
      public function BattleBackgroundPetListPanel(param1:BattleBackground)
      {
         super("material/battlebackground_res","mmo.material.battlebackground.PetList");
         this._bgData = param1;
      }
      
      override protected function addListeners() : void
      {
         super.addListeners();
      }
      
      override protected function initClickMap(param1:Object) : void
      {
         super.initClickMap(param1);
      }
      
      override protected function initComponents() : void
      {
         super.initComponents();
         this.initPage();
      }
      
      private function initPage() : void
      {
         this._pageComS = new PageComponentStrategy([],null,CELLS_PER_PAGE);
         this._pageComS.setCellRenderer(BackgroundPetIconCell);
         addStrategy(this._pageComS);
         if(this._bgData.petIds.length > 0)
         {
            forSvc(IPetDataService,function(param1:IPetDataService):*
            {
               var petIds:* = undefined;
               var svc:IPetDataService = param1;
               petIds = [];
               _bgData.petIds.forEach(function(param1:*, param2:*, param3:*):*
               {
                  var _loc4_:* = svc.getPetOrderEvoLink(param1).concat();
                  petIds = petIds.concat(_loc4_);
               });
               _pageComS.updateData(petIds,1,true);
            });
         }
         else
         {
            forSvc(IChangePetSkinService,function(param1:IChangePetSkinService):*
            {
               var svc:IChangePetSkinService = param1;
               var petIds:* = _bgData.groupIds.map(function(param1:int, param2:*, param3:*):*
               {
                  return svc.getRaceIdByGroupId(param1);
               });
               _pageComS.updateData(petIds,1,true);
            });
         }
      }
      
      private function updatePage() : void
      {
         this._pageComS.updateCurrentPage();
      }
   }
}

