#!/bin/bash

# Download freely available papers on consciousness and computation
# Run: bash download-papers.sh

set -e

PAPERS_DIR="$(cd "$(dirname "$0")/papers" && pwd)"
mkdir -p "$PAPERS_DIR/arxiv" "$PAPERS_DIR/open-access"

echo "================================================="
echo "Downloading freely available papers..."
echo "================================================="
echo ""

# arXiv Papers (pre-prints, freely available)

echo "1. Vaswani et al. (2017) - Attention Is All You Need"
curl -L -o "$PAPERS_DIR/arxiv/vaswani2017attention.pdf" \
  "https://arxiv.org/pdf/1706.03762.pdf" 2>/dev/null && echo "   ✓ Downloaded" || echo "   ✗ Failed"

echo "2. Brown et al. (2020) - Language Models are Few-Shot Learners (GPT-3)"
curl -L -o "$PAPERS_DIR/arxiv/brown2020gpt3.pdf" \
  "https://arxiv.org/pdf/2005.14165.pdf" 2>/dev/null && echo "   ✓ Downloaded" || echo "   ✗ Failed"

echo "3. Wei et al. (2022) - Chain-of-Thought Prompting"
curl -L -o "$PAPERS_DIR/arxiv/wei2022chainofthought.pdf" \
  "https://arxiv.org/pdf/2201.11903.pdf" 2>/dev/null && echo "   ✓ Downloaded" || echo "   ✗ Failed"

echo "4. Yao et al. (2023) - ReAct: Synergizing Reasoning and Acting"
curl -L -o "$PAPERS_DIR/arxiv/yao2023react.pdf" \
  "https://arxiv.org/pdf/2210.03629.pdf" 2>/dev/null && echo "   ✓ Downloaded" || echo "   ✗ Failed"

echo "5. Schick et al. (2023) - Toolformer"
curl -L -o "$PAPERS_DIR/arxiv/schick2023toolformer.pdf" \
  "https://arxiv.org/pdf/2302.04761.pdf" 2>/dev/null && echo "   ✓ Downloaded" || echo "   ✗ Failed"

echo "6. Lewis et al. (2020) - Retrieval-Augmented Generation"
curl -L -o "$PAPERS_DIR/arxiv/lewis2020rag.pdf" \
  "https://arxiv.org/pdf/2005.11401.pdf" 2>/dev/null && echo "   ✓ Downloaded" || echo "   ✗ Failed"

echo "7. Bahdanau et al. (2014) - Neural Machine Translation (Attention)"
curl -L -o "$PAPERS_DIR/arxiv/bahdanau2014attention.pdf" \
  "https://arxiv.org/pdf/1409.0473.pdf" 2>/dev/null && echo "   ✓ Downloaded" || echo "   ✗ Failed"

echo "8. Tegmark (2000) - Importance of Quantum Decoherence in Brain"
curl -L -o "$PAPERS_DIR/arxiv/tegmark2000quantum.pdf" \
  "https://arxiv.org/pdf/quant-ph/9907009.pdf" 2>/dev/null && echo "   ✓ Downloaded" || echo "   ✗ Failed"

echo "9. Koch & Tsuchiya (2007) - Attention and Consciousness"
curl -L -o "$PAPERS_DIR/arxiv/koch2007attention.pdf" \
  "https://arxiv.org/pdf/q-bio/0701013.pdf" 2>/dev/null && echo "   ✓ Downloaded" || echo "   ✗ Failed"

echo "10. Dehaene et al. (2011) - Global Workspace Model of Conscious Access"
curl -L -o "$PAPERS_DIR/arxiv/dehaene2011workspace.pdf" \
  "https://arxiv.org/pdf/1109.2413.pdf" 2>/dev/null && echo "   ✓ Downloaded" || echo "   ✗ Failed"

# Open Access Papers (freely available from publishers)

echo ""
echo "11. Tononi (2004) - An Information Integration Theory of Consciousness"
curl -L -o "$PAPERS_DIR/open-access/tononi2004iit.pdf" \
  "https://bmcneurosci.biomedcentral.com/counter/pdf/10.1186/1471-2202-5-42.pdf" 2>/dev/null && echo "   ✓ Downloaded" || echo "   ✗ Failed"

echo "12. Shannon (1948) - A Mathematical Theory of Communication"
curl -L -o "$PAPERS_DIR/open-access/shannon1948information.pdf" \
  "https://people.math.harvard.edu/~ctm/entropy.pdf" 2>/dev/null && echo "   ✓ Downloaded" || echo "   ✗ Failed"

echo "13. Turing (1950) - Computing Machinery and Intelligence"
curl -L -o "$PAPERS_DIR/open-access/turing1950computing.pdf" \
  "https://redirect.cs.umbc.edu/courses/471/papers/turing.pdf" 2>/dev/null && echo "   ✓ Downloaded" || echo "   ✗ Failed"

echo "14. Searle (1980) - Minds, Brains, and Programs"
curl -L -o "$PAPERS_DIR/open-access/searle1980minds.pdf" \
  "https://cogprints.org/7150/1/10.1.1.83.5248.pdf" 2>/dev/null && echo "   ✓ Downloaded" || echo "   ✗ Failed"

echo "15. Nagel (1974) - What Is It Like to Be a Bat?"
# This is often available on author's page
curl -L -o "$PAPERS_DIR/open-access/nagel1974bat.pdf" \
  "https://philosophy.as.nyu.edu/docs/IO/1775/Nagel_Bat.pdf" 2>/dev/null && echo "   ✓ Downloaded" || echo "   ✗ Failed"

echo "16. Chalmers (1995) - Facing Up to the Problem of Consciousness"
curl -L -o "$PAPERS_DIR/open-access/chalmers1995facing.pdf" \
  "https://consc.net/papers/facing.pdf" 2>/dev/null && echo "   ✓ Downloaded" || echo "   ✗ Failed"

echo "17. Chalmers (1996) - The Conscious Mind (Introduction)"
curl -L -o "$PAPERS_DIR/open-access/chalmers1996conscious.pdf" \
  "https://consc.net/papers/closing.pdf" 2>/dev/null && echo "   ✓ Downloaded" || echo "   ✗ Failed"

echo "18. Clark & Chalmers (1998) - The Extended Mind"
curl -L -o "$PAPERS_DIR/open-access/clark1998extended.pdf" \
  "https://consc.net/papers/extended.pdf" 2>/dev/null && echo "   ✓ Downloaded" || echo "   ✗ Failed"

echo "19. Dennett (1991) - Consciousness Explained (Selection)"
curl -L -o "$PAPERS_DIR/open-access/dennett1991consciousness.pdf" \
  "https://philosophy.as.nyu.edu/docs/IO/1775/Dennett_ConsciousnessExplained.pdf" 2>/dev/null && echo "   ✓ Downloaded" || echo "   ✗ Failed"

echo "20. Tononi & Koch (2015) - Consciousness: Here, There and Everywhere?"
curl -L -o "$PAPERS_DIR/open-access/tononi2015consciousness.pdf" \
  "https://royalsocietypublishing.org/doi/pdf/10.1098/rstb.2014.0167" 2>/dev/null && echo "   ✓ Downloaded" || echo "   ✗ Failed"

# Additional freely available papers

echo ""
echo "21. Sun (2007) - Cognitive Architectures (CLARION)"
curl -L -o "$PAPERS_DIR/open-access/sun2007clarion.pdf" \
  "https://www.cogsci.rpi.edu/~rsun/clarion-papers/jetai07.pdf" 2>/dev/null && echo "   ✓ Downloaded" || echo "   ✗ Failed"

echo "22. Botvinick et al. (2001) - Conflict Monitoring"
curl -L -o "$PAPERS_DIR/open-access/botvinick2001conflict.pdf" \
  "https://www.psy.vanderbilt.edu/faculty/botvinick/papers/2001/Botvinicketal2001.pdf" 2>/dev/null && echo "   ✓ Downloaded" || echo "   ✗ Failed"

echo "23. Koriat (2007) - Metacognition and Consciousness"
curl -L -o "$PAPERS_DIR/open-access/koriat2007metacognition.pdf" \
  "https://www.researchgate.net/publication/247643622_Metacognition_and_Consciousness" 2>/dev/null && echo "   ✓ Downloaded" || echo "   ✗ Failed"

echo "24. Cowan (2001) - The Magical Number 4"
curl -L -o "$PAPERS_DIR/open-access/cowan2001magical4.pdf" \
  "https://www.ncbi.nlm.nih.gov/pmc/articles/PMC2868628/pdf/nihms195285.pdf" 2>/dev/null && echo "   ✓ Downloaded" || echo "   ✗ Failed"

echo "25. Baars (2002) - The Conscious Access Hypothesis"
curl -L -o "$PAPERS_DIR/open-access/baars2002consciousaccess.pdf" \
  "https://www.ncbi.nlm.nih.gov/pmc/articles/PMC3932659/pdf/nihms554884.pdf" 2>/dev/null && echo "   ✓ Downloaded" || echo "   ✗ Failed"

# Artificial Life & Autonomy (for the "code organism" study track)
# See resources/artificial-life-reading-list.md for the full annotated list.

echo ""
echo "26. Friston (2010) - The free-energy principle: a unified brain theory?"
curl -L -o "$PAPERS_DIR/open-access/friston2010freeenergy.pdf" \
  "https://www.fil.ion.ucl.ac.uk/~karl/The%20free-energy%20principle%20A%20unified%20brain%20theory.pdf" 2>/dev/null && echo "   ✓ Downloaded" || echo "   ✗ Failed"

echo "27. Bedau et al. (2000) - Open Problems in Artificial Life"
curl -L -o "$PAPERS_DIR/open-access/bedau2000alife.pdf" \
  "https://direct.mit.edu/artl/article-pdf/6/4/363/1661200/106454600300103683.pdf" 2>/dev/null && echo "   ✓ Downloaded" || echo "   ✗ Failed"

echo "28. Barandiaran, Di Paolo & Rohde (2009) - Defining Agency"
curl -L -o "$PAPERS_DIR/open-access/barandiaran2009agency.pdf" \
  "https://barandiaran.net/textos/pdf/Barandiaran_DiPaolo_Rohde_2009_Defining_Agency.pdf" 2>/dev/null && echo "   ✓ Downloaded" || echo "   ✗ Failed"

# Summary

echo ""
echo "================================================="
echo "Download Summary"
echo "================================================="
echo ""

ARXIV_COUNT=$(ls -1 "$PAPERS_DIR/arxiv"/*.pdf 2>/dev/null | wc -l | tr -d ' ')
OA_COUNT=$(ls -1 "$PAPERS_DIR/open-access"/*.pdf 2>/dev/null | wc -l | tr -d ' ')

echo "arXiv papers: $ARXIV_COUNT"
echo "Open access papers: $OA_COUNT"
echo "Total: $((ARXIV_COUNT + OA_COUNT))"
echo ""
echo "Location: $PAPERS_DIR"
echo ""
echo "Note: Some downloads may fail due to URL changes."
echo "For paywalled papers, access through your institution or Sci-Hub."
