#!/bin/bash
# Pipeline CI - Lab02

[ -f package.json ] || { echo "✗ package.json non trouvé"; exit 1; }

echo ""
echo "=== PIPELINE CI ==="
echo ""

FAILED=0

# 1. Dépendances
echo "[1/7] Dépendances..."
command -v pnpm &>/dev/null || { echo "✗ pnpm non installé"; exit 1; }
pnpm install >/dev/null 2>&1 || FAILED=$((FAILED+1))
rm -rf node_modules
pnpm install >/dev/null 2>&1 || FAILED=$((FAILED+1))
echo "✓ Dépendances"

# 2. TypeScript
echo "[2/7] Type-checking..."
pnpm nuxt typecheck >/dev/null 2>&1 && echo "✓ Type-checking" || { echo "✗ Type-checking"; FAILED=$((FAILED+1)); }

# 3. ESLint
echo "[3/7] Linting..."
pnpm lint >/dev/null 2>&1 && echo "✓ Linting" || { echo "✗ Linting"; FAILED=$((FAILED+1)); }

# 4. Build
echo "[4/7] Build..."
rm -rf .output 2>/dev/null
pnpm nuxt build >/dev/null 2>&1 && echo "✓ Build" || { echo "✗ Build"; FAILED=$((FAILED+1)); }

# 5. Tests
echo "[5/7] Tests..."
pnpm test >/dev/null 2>&1 && echo "✓ Tests" || { echo "✗ Tests"; FAILED=$((FAILED+1)); }

# 6. Dépendances obsolètes
echo "[6/7] Audit dépendances..."
mkdir -p reports
pnpm outdated > reports/outdated.txt 2>&1
echo "✓ Audit dépendances"

# 7. Sécurité
echo "[7/7] Audit sécurité..."
pnpm audit > reports/audit.txt 2>&1
echo "✓ Audit sécurité"

echo ""
if [ $FAILED -eq 0 ]; then
  echo "✓ SUCCÈS"
  exit 0
else
  echo "✗ ERREURS ($FAILED)"
  exit 1
fi
