'use client';

import { useState } from 'react';

type DosingHerb = { id: number; common_name: string; latin_name: string; plant_part: string | null };

export function useModalState() {
  const [flashcardsOpen, setFlashcardsOpen] = useState(false);
  const [energeticsQuizOpen, setEnergeticsQuizOpen] = useState(false);
  const [herbFilterOpen, setHerbFilterOpen] = useState(false);
  const [formulaBuilderOpen, setFormulaBuilderOpen] = useState(false);
  const [dosingCalculatorOpen, setDosingCalculatorOpen] = useState(false);
  const [doubleExtractionOpen, setDoubleExtractionOpen] = useState(false);
  const [menstruumCalculatorOpen, setMenstruumCalculatorOpen] = useState(false);
  const [dosingInitialHerbs, setDosingInitialHerbs] = useState<DosingHerb[]>([]);
  const [mooreAssessmentOpen, setMooreAssessmentOpen] = useState(false);
  const [intakeOpen, setIntakeOpen] = useState(false);
  const [bodyDiagramOpen, setBodyDiagramOpen] = useState(false);
  const [helpOpen, setHelpOpen] = useState(false);
  const [flowerEssenceQuizOpen, setFlowerEssenceQuizOpen] = useState(false);
  const [classQuizOpen, setClassQuizOpen] = useState(false);
  const [openQuizClass, setOpenQuizClass] = useState<string | null>(null);
  const [loginOpen, setLoginOpen] = useState(false);
  const [mentalPictureOpen, setMentalPictureOpen] = useState(false);
  const [flowchartOpen, setFlowchartOpen] = useState(false);
  const [uberSearchOpen, setUberSearchOpen] = useState(false);
  const [openDropdown, setOpenDropdown] = useState<'browse' | 'practice' | 'formulation' | 'quizzes' | null>(null);

  const closeAll = () => {
    setFlashcardsOpen(false);
    setEnergeticsQuizOpen(false);
    setHerbFilterOpen(false);
    setFormulaBuilderOpen(false);
    setDosingCalculatorOpen(false);
    setDoubleExtractionOpen(false);
    setMenstruumCalculatorOpen(false);
    setMooreAssessmentOpen(false);
    setIntakeOpen(false);
    setBodyDiagramOpen(false);
    setHelpOpen(false);
    setFlowerEssenceQuizOpen(false);
    setClassQuizOpen(false);
    setLoginOpen(false);
    setMentalPictureOpen(false);
    setFlowchartOpen(false);
    setUberSearchOpen(false);
    setOpenDropdown(null);
  };

  return {
    flashcardsOpen, setFlashcardsOpen,
    energeticsQuizOpen, setEnergeticsQuizOpen,
    herbFilterOpen, setHerbFilterOpen,
    formulaBuilderOpen, setFormulaBuilderOpen,
    dosingCalculatorOpen, setDosingCalculatorOpen,
    doubleExtractionOpen, setDoubleExtractionOpen,
    menstruumCalculatorOpen, setMenstruumCalculatorOpen,
    dosingInitialHerbs, setDosingInitialHerbs,
    mooreAssessmentOpen, setMooreAssessmentOpen,
    intakeOpen, setIntakeOpen,
    bodyDiagramOpen, setBodyDiagramOpen,
    helpOpen, setHelpOpen,
    flowerEssenceQuizOpen, setFlowerEssenceQuizOpen,
    classQuizOpen, setClassQuizOpen,
    openQuizClass, setOpenQuizClass,
    loginOpen, setLoginOpen,
    mentalPictureOpen, setMentalPictureOpen,
    flowchartOpen, setFlowchartOpen,
    uberSearchOpen, setUberSearchOpen,
    openDropdown, setOpenDropdown,
    closeAll,
  };
}
